output "application_client_id" {
  description = "Client ID of the existing application"
  value       = data.azuread_application.existing_app.client_id
}

output "service_principal_object_id" {
  description = "Object ID of the existing application's Service Principal"
  value       = data.azuread_service_principal.app_sp.object_id
}

output "assigned_permissions" {
  description = "List of Microsoft Graph permissions assigned to the application"
  value = [
    "Directory.Read.All",
    "Group.Read.All",
    "Organization.Read.All",
    "Reports.Read.All"
  ]
}
