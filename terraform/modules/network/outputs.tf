output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.name
}

output "location" {
  description = "Azure region"
  value       = azurerm_resource_group.main.location
}

output "vnet_id" {
  description = "ID of the virtual network"
  value       = azurerm_virtual_network.main.id
}

output "vnet_name" {
  description = "Name of the virtual network"
  value       = azurerm_virtual_network.main.name
}

output "subnet_ids" {
  description = "Map of subnet names to IDs"
  value       = { for k, v in azurerm_subnet.subnets : k => v.id }
}

output "subnet_names" {
  description = "Map of subnet keys to names"
  value       = { for k, v in azurerm_subnet.subnets : k => v.name }
}

output "databricks_public_nsg_association_id" {
  description = "ID of Databricks public NSG association"
  value       = azurerm_subnet_network_security_group_association.databricks_public.id
}

output "databricks_private_nsg_association_id" {
  description = "ID of Databricks private NSG association"
  value       = azurerm_subnet_network_security_group_association.databricks_private.id
}
