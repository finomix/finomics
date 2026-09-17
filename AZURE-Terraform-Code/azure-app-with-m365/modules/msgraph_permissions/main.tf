# ============================================================
# Module: msgraph_permissions
# Purpose: Assigns Microsoft Graph application permissions
#          to a Service Principal.
#          Permissions: Directory.Read.All, Group.Read.All,
#          Organization.Read.All, Reports.Read.All
# ============================================================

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
  principal_object_id = var.service_principal_object_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
