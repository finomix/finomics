output "app_id" {
  description = "Azure AD Application Object ID"
  value       = azuread_application.app.id
}

output "client_id" {
  description = "Application (Client) ID"
  value       = azuread_application.app.client_id
}

output "client_secret" {
  description = "Client Secret Value"
  sensitive   = true
  value       = azuread_application_password.app_secret.value
}

output "service_principal_object_id" {
  description = "Service Principal Object ID"
  value       = azuread_service_principal.sp.object_id
}

output "wait_trigger" {
  description = "Used as a depends_on trigger to ensure SP is fully propagated before assigning permissions"
  value       = time_sleep.wait_for_sp.id
}
