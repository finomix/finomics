output "storage_account_name" {
  description = "Name of the created Storage Account"
  value       = azurerm_storage_account.sa.name
}

output "storage_account_id" {
  description = "Resource ID of the Storage Account"
  value       = azurerm_storage_account.sa.id
}

output "container_name" {
  description = "Name of the created Blob container"
  value       = azurerm_storage_container.container.name
}

output "connection_string" {
  description = "Primary connection string of the Storage Account (sensitive)"
  sensitive   = true
  value       = azurerm_storage_account.sa.primary_connection_string
}

output "resource_group_name" {
  description = "Name of the created Resource Group"
  value       = azurerm_resource_group.rg.name
}
