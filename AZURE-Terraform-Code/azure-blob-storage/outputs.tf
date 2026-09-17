output "storage_account_name" {
  description = "Name of the created Storage Account"
  value       = module.storage_adls.storage_account_name
}

output "storage_account_id" {
  description = "Resource ID of the Storage Account"
  value       = module.storage_adls.storage_account_id
}

output "container_name" {
  description = "Name of the created Blob container"
  value       = module.storage_adls.container_name
}

output "connection_string" {
  description = "Primary connection string of the Storage Account (sensitive)"
  sensitive   = true
  value       = module.storage_adls.connection_string
}

output "resource_group_name" {
  description = "Name of the created Resource Group"
  value       = module.storage_adls.resource_group_name
}
