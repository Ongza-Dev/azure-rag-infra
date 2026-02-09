# Storage Module - Data Lake Gen2 with Medallion Architecture
# Bronze: Raw data | Silver: Cleaned data | Gold: Business-ready data

resource "azurerm_storage_account" "datalake" {
  name                     = "${var.prefix}st${var.environment}${var.location_short}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = var.environment == "prod" ? "GRS" : "LRS"
  account_kind             = "StorageV2"
  is_hns_enabled           = true  # Enable hierarchical namespace for Data Lake Gen2
  
  # Security settings
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  
  tags = var.tags
}

# Data Lake containers for medallion architecture
resource "azurerm_storage_data_lake_gen2_filesystem" "containers" {
  for_each = var.data_lake_containers

  name               = each.value.name
  storage_account_id = azurerm_storage_account.datalake.id
}

# Lifecycle management policy - Move data through tiers to optimize costs
resource "azurerm_storage_management_policy" "lifecycle" {
  storage_account_id = azurerm_storage_account.datalake.id

  rule {
    name    = "bronze-lifecycle"
    enabled = true

    filters {
      prefix_match = ["bronze/"]
      blob_types   = ["blockBlob"]
    }

    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than    = 30  # Move to cool after 30 days
        tier_to_archive_after_days_since_modification_greater_than = 90  # Archive after 90 days
      }
    }
  }

  rule {
    name    = "silver-lifecycle"
    enabled = true

    filters {
      prefix_match = ["silver/"]
      blob_types   = ["blockBlob"]
    }

    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than = 60
      }
    }
  }
}

# Private endpoint for secure access
resource "azurerm_private_endpoint" "storage" {
  name                = "${var.prefix}-pe-storage-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                           = "${var.prefix}-psc-storage-${var.environment}"
    private_connection_resource_id = azurerm_storage_account.datalake.id
    is_manual_connection           = false
    subresource_names              = ["dfs"]  # Data Lake endpoint
  }

  tags = var.tags
}
