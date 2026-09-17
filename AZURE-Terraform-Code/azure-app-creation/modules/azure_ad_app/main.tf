# ============================================================
# Module: azure_ad_app
# Purpose: Creates an Azure AD Application, Client Secret,
#          and Service Principal with SP propagation wait.
# ============================================================

# --------------------------------
# Create Azure AD Application
# --------------------------------
resource "azuread_application" "app" {
  display_name = var.application_name
}

# --------------------------------
# Secret Rotation Timer
# --------------------------------
resource "time_rotating" "secret_rotation" {
  rotation_days = var.secret_rotation_days
}

# --------------------------------
# Create Client Secret
# --------------------------------
resource "azuread_application_password" "app_secret" {
  application_id = azuread_application.app.id
  display_name   = "${var.application_name}-secret"

  end_date = timeadd(
    timestamp(),
    "${time_rotating.secret_rotation.rotation_days * 24}h"
  )

  lifecycle {
    ignore_changes = [end_date]
  }
}

# --------------------------------
# Create Service Principal
# --------------------------------
resource "azuread_service_principal" "sp" {
  client_id = azuread_application.app.client_id
}

# --------------------------------
# Wait for SP propagation (20s)
# --------------------------------
resource "time_sleep" "wait_for_sp" {
  depends_on      = [azuread_service_principal.sp]
  create_duration = "20s"
}
