# Output values for deployed infrastructure

output "resource_group_name" {
  description = "Name of the resource group"
  value       = module.network.resource_group_name
}

output "vnet_id" {
  description = "ID of the virtual network"
  value       = module.network.vnet_id
}

output "storage_account_name" {
  description = "Name of the Data Lake storage account"
  value       = module.storage.storage_account_name
}

output "storage_account_primary_endpoint" {
  description = "Primary endpoint for Data Lake storage"
  value       = module.storage.primary_dfs_endpoint
}

output "openai_endpoint" {
  description = "Endpoint URL for Azure OpenAI service"
  value       = module.openai.openai_endpoint
}

output "openai_key" {
  description = "Primary key for Azure OpenAI (sensitive)"
  value       = module.openai.openai_primary_key
  sensitive   = true
}

output "ai_search_endpoint" {
  description = "Endpoint URL for AI Search service"
  value       = module.ai_search.search_endpoint
}

output "ai_search_key" {
  description = "Primary admin key for AI Search (sensitive)"
  value       = module.ai_search.search_primary_key
  sensitive   = true
}

output "postgres_fqdn" {
  description = "Fully qualified domain name of PostgreSQL server"
  value       = module.postgres.postgresql_fqdn
}

output "postgres_connection_string" {
  description = "PostgreSQL connection string (sensitive)"
  value       = module.postgres.connection_string
  sensitive   = true
}

output "redis_hostname" {
  description = "Hostname of Redis cache"
  value       = module.redis.redis_hostname
}

output "redis_connection_string" {
  description = "Redis connection string (sensitive)"
  value       = module.redis.redis_connection_string
  sensitive   = true
}

output "aks_cluster_name" {
  description = "Name of the AKS cluster"
  value       = module.aks.cluster_name
}

output "aks_cluster_fqdn" {
  description = "FQDN of the AKS cluster"
  value       = module.aks.cluster_fqdn
}

output "databricks_workspace_url" {
  description = "URL of the Databricks workspace"
  value       = module.databricks.workspace_url
}

output "databricks_workspace_id" {
  description = "ID of the Databricks workspace"
  value       = module.databricks.workspace_id
}

# Instructions for connecting to deployed services
output "next_steps" {
  description = "Next steps after deployment"
  value = <<-EOT
    
    ✅ Infrastructure deployed successfully!
    
    Next steps:
    1. Configure kubectl: az aks get-credentials --resource-group ${module.network.resource_group_name} --name ${module.aks.cluster_name}
    2. Access Databricks: ${module.databricks.workspace_url}
    3. Test OpenAI: curl ${module.openai.openai_endpoint}
    4. View sensitive outputs: terraform output -json
    
    Documentation: https://github.com/Ongza-Dev/azure-rag-infrastructure
  EOT
}
