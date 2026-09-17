# ============================================================
# Module: m365_permissions
# Purpose: Assigns Microsoft Graph API permissions to an
#          EXISTING Azure AD Application (App Registration).
#          Permissions: Directory.Read.All, Group.Read.All,
#          Organization.Read.All, Reports.Read.All
# ============================================================

# --------------------------------
# Look up the Existing App Registration
# --------------------------------
data "azuread_application" "existing_app" {
  display_name = var.app_display_name
}

# --------------------------------
# Look up the Existing Service Principal
# --------------------------------
data "azuread_service_principal" "app_sp" {
  client_id = data.azuread_application.existing_app.client_id
}

# --------------------------------
# Microsoft Graph Service Principal
# --------------------------------
data "azuread_service_principal" "msgraph" {
  display_name = "Microsoft Graph"
}

# --------------------------------
# Assign Microsoft Graph API Permissions
# --------------------------------
resource "azuread_app_role_assignment" "graph_permissions" {
  for_each = {
    Directory_Read_All    = data.azuread_service_principal.msgraph.app_role_ids["Directory.Read.All"]
    Group_Read_All        = data.azuread_service_principal.msgraph.app_role_ids["Group.Read.All"]
    Organization_Read_All = data.azuread_service_principal.msgraph.app_role_ids["Organization.Read.All"]
    Reports_Read_All      = data.azuread_service_principal.msgraph.app_role_ids["Reports.Read.All"]
  }

  app_role_id         = each.value
  principal_object_id = data.azuread_service_principal.app_sp.object_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
