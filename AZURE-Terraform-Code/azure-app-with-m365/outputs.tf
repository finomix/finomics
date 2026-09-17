output "application_object_id" {
  description = "Azure AD Application Object ID"
  value       = module.azure_ad_app.app_id
}

output "client_id" {
  description = "Application (Client) ID"
  value       = module.azure_ad_app.client_id
}

output "client_secret" {
  description = "Client Secret Value (sensitive)"
  sensitive   = true
  value       = module.azure_ad_app.client_secret
}

output "service_principal_object_id" {
  description = "Service Principal Object ID"
  value       = module.azure_ad_app.service_principal_object_id
}

output "subscriptions_assigned" {
  description = "List of subscription IDs where RBAC roles were assigned"
  value       = module.azure_role_assignments.subscription_ids
}

output "graph_permissions_assigned" {
  description = "List of Microsoft Graph permissions assigned"
  value       = module.msgraph_permissions.assigned_permissions
}
