# Azure RAG Infrastructure - Development Environment
# This configuration deploys a complete RAG pipeline on Azure

terraform {
  required_version = ">= 1.5"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.4"
    }
  }
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = true
    }
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}

# Generate random suffix for globally unique names
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# Local variables for consistent naming and tagging
locals {
  # Naming convention: {project}-{resource}-{environment}-{location}
  prefix         = var.project_name
  location_short = var.location_short
  
  # Common tags applied to all resources for cost tracking and management
  common_tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
    Repository  = "azure-rag-infrastructure"
  }

  # Data Lake containers following medallion architecture
  # Bronze: Raw data ingestion
  # Silver: Cleaned and validated data
  # Gold: Business-level aggregated data
  data_lake_containers = {
    bronze = { name = "bronze", access_type = "private" }
    silver = { name = "silver", access_type = "private" }
    gold   = { name = "gold", access_type = "private" }
  }

  # Subnet configuration for service isolation
  # Each service gets its own subnet for security and network policies
  subnets = {
    aks_system = {
      name             = "${local.prefix}-snet-aks-system-${var.environment}"
      address_prefixes = ["10.0.1.0/24"]
    }
    aks_user = {
      name             = "${local.prefix}-snet-aks-user-${var.environment}"
      address_prefixes = ["10.0.2.0/23"]
    }
    postgresql = {
      name             = "${local.prefix}-snet-postgresql-${var.environment}"
      address_prefixes = ["10.0.4.0/24"]
    }
    databricks_public = {
      name             = "${local.prefix}-snet-databricks-public-${var.environment}"
      address_prefixes = ["10.0.5.0/24"]
    }
    databricks_private = {
      name             = "${local.prefix}-snet-databricks-private-${var.environment}"
      address_prefixes = ["10.0.6.0/24"]
    }
    private_endpoints = {
      name             = "${local.prefix}-snet-private-endpoints-${var.environment}"
      address_prefixes = ["10.0.7.0/24"]
    }
  }
}

# Network Module: Foundation for all services
# Creates VNet, subnets, NSGs, and network security rules
module "network" {
  source = "../../modules/network"

  prefix             = local.prefix
  environment        = var.environment
  location           = var.location
  location_short     = local.location_short
  vnet_address_space = ["10.0.0.0/16"]
  subnets            = local.subnets
  tags               = local.common_tags
}

# Storage Module: Data Lake Gen2 for RAG pipeline
# Implements medallion architecture with lifecycle policies
module "storage" {
  source = "../../modules/storage"

  prefix                     = local.prefix
  resource_group_name        = module.network.resource_group_name
  location                   = module.network.location
  environment                = var.environment
  location_short             = local.location_short
  data_lake_containers       = local.data_lake_containers
  private_endpoint_subnet_id = module.network.subnet_ids["private_endpoints"]
  tags                       = local.common_tags

  depends_on = [module.network]
}

# OpenAI Module: GPT-4 and embeddings for RAG
# Deployed with private endpoint for secure access
module "openai" {
  source = "../../modules/openai"

  prefix                     = local.prefix
  environment                = var.environment
  resource_group_name        = module.network.resource_group_name
  location                   = var.openai_location
  location_short             = local.location_short
  private_endpoint_subnet_id = module.network.subnet_ids["private_endpoints"]
  tags                       = local.common_tags

  depends_on = [module.network]
}

# AI Search Module: Vector search for semantic retrieval
# Enables similarity search over document embeddings
module "ai_search" {
  source = "../../modules/ai_search"

  prefix                     = local.prefix
  environment                = var.environment
  resource_group_name        = module.network.resource_group_name
  location                   = module.network.location
  location_short             = local.location_short
  private_endpoint_subnet_id = module.network.subnet_ids["private_endpoints"]
  sku                        = var.environment == "prod" ? "standard" : "basic"
  tags                       = local.common_tags

  depends_on = [module.network]
}

# PostgreSQL Module: Metadata and application database
# VNet-integrated for secure access from AKS
module "postgres" {
  source = "../../modules/postgres"

  prefix               = local.prefix
  environment          = var.environment
  resource_group_name  = module.network.resource_group_name
  location             = module.network.location
  location_short       = local.location_short
  postgresql_subnet_id = module.network.subnet_ids["postgresql"]
  admin_username       = var.postgresql_admin_username
  admin_password       = var.postgresql_admin_password
  database_name        = "ragdb"
  sku_name             = var.environment == "prod" ? "GP_Standard_D2s_v3" : "B_Standard_B1ms"
  tags                 = local.common_tags

  depends_on = [module.network]
}

# Redis Module: Caching layer for query results and sessions
# Improves response time and reduces OpenAI API calls
module "redis" {
  source = "../../modules/redis"

  prefix                     = local.prefix
  environment                = var.environment
  resource_group_name        = module.network.resource_group_name
  location                   = module.network.location
  location_short             = local.location_short
  private_endpoint_subnet_id = module.network.subnet_ids["private_endpoints"]
  sku_name                   = var.environment == "prod" ? "Standard" : "Basic"
  tags                       = local.common_tags

  depends_on = [module.network]
}

# AKS Module: Kubernetes cluster for application hosting
# Separate system and user node pools for workload isolation
module "aks" {
  source = "../../modules/aks"

  prefix                     = local.prefix
  environment                = var.environment
  resource_group_name        = module.network.resource_group_name
  location                   = module.network.location
  location_short             = local.location_short
  aks_system_subnet_id       = module.network.subnet_ids["aks_system"]
  aks_user_subnet_id         = module.network.subnet_ids["aks_user"]
  vnet_id                    = module.network.vnet_id
  kubernetes_version         = var.kubernetes_version
  system_node_count          = var.environment == "prod" ? 3 : 2
  user_node_count            = var.environment == "prod" ? 3 : 2
  tags                       = local.common_tags

  depends_on = [module.network]
}

# Databricks Module: Data processing and ML workspace
# VNet-injected for secure data access
module "databricks" {
  source = "../../modules/databricks"

  prefix                         = local.prefix
  environment                    = var.environment
  resource_group_name            = module.network.resource_group_name
  location                       = module.network.location
  location_short                 = local.location_short
  vnet_id                        = module.network.vnet_id
  databricks_public_subnet_name  = module.network.subnet_names["databricks_public"]
  databricks_private_subnet_name = module.network.subnet_names["databricks_private"]
  sku                            = var.environment == "prod" ? "premium" : "standard"
  tags                           = local.common_tags

  depends_on = [module.network]
}
