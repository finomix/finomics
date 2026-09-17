output "application_client_id" {
  description = "Client ID of the existing application"
  value       = module.m365_permissions.application_client_id
}

output "service_principal_object_id" {
  description = "Object ID of the existing application's Service Principal"
  value       = module.m365_permissions.service_principal_object_id
}

output "assigned_permissions" {
  description = "List of Microsoft Graph permissions assigned"
  value       = module.m365_permissions.assigned_permissions
}
