# ============================================================
# Module: azure_role_assignments
# Purpose: Assigns Reader, Cost Management Reader,
#          Advisor Reviews Reader, and Tag Contributor roles
#          to a Service Principal across ALL subscriptions.
# ============================================================

# --------------------------------
# Fetch All Subscriptions
# --------------------------------
data "azurerm_subscriptions" "all" {}

locals {
  subs_map = {
    for s in data.azurerm_subscriptions.all.subscriptions :
    s.subscription_id => "/subscriptions/${s.subscription_id}"
  }
}

# --------------------------------
# Assign Reader Role
# --------------------------------
resource "azurerm_role_assignment" "reader" {
  for_each             = local.subs_map
  scope                = each.value
  role_definition_name = "Reader"
  principal_id         = var.service_principal_object_id
}

# --------------------------------
# Assign Cost Management Reader
# --------------------------------
resource "azurerm_role_assignment" "cost_reader" {
  for_each             = local.subs_map
  scope                = each.value
  role_definition_name = "Cost Management Reader"
  principal_id         = var.service_principal_object_id
}

# --------------------------------
# Assign Advisor Reviews Reader
# --------------------------------
resource "azurerm_role_assignment" "advisor_reader" {
  for_each             = local.subs_map
  scope                = each.value
  role_definition_name = "Advisor Reviews Reader"
  principal_id         = var.service_principal_object_id
}

# --------------------------------
# Assign Tag Contributor
# --------------------------------
resource "azurerm_role_assignment" "tag_contributor" {
  for_each             = local.subs_map
  scope                = each.value
  role_definition_name = "Tag Contributor"
  principal_id         = var.service_principal_object_id
}
