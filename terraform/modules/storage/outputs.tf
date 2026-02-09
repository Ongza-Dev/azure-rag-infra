output "storage_account_id" {
  description = "ID of the storage account"
  value       = azurerm_storage_account.datalake.id
}

output "storage_account_name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.datalake.name
}

output "primary_dfs_endpoint" {
  description = "Primary Data Lake endpoint"
  value       = azurerm_storage_account.datalake.primary_dfs_endpoint
}

output "container_names" {
  description = "Names of created containers"
  value       = { for k, v in azurerm_storage_data_lake_gen2_filesystem.containers : k => v.name }
}
