# ============================================================
# Module: storage_adls
# Purpose: Creates an Azure Resource Group, ADLS Gen2 Storage
#          Account, Blob Container, grants Storage Blob Data
#          Reader role, and sets POSIX ACLs on the focus/ dir.
# ============================================================

# --------------------------------
# Resource Group
# --------------------------------
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

# --------------------------------
# Storage Account (ADLS Gen2 — HNS enabled)
# --------------------------------
resource "azurerm_storage_account" "sa" {
  name                       = var.storage_account_name
  resource_group_name        = azurerm_resource_group.rg.name
  location                   = azurerm_resource_group.rg.location
  account_tier               = "Standard"
  account_replication_type   = "RAGRS"
  account_kind               = "StorageV2"
  https_traffic_only_enabled = true
  is_hns_enabled             = true # Required for ADLS Gen2
}

# --------------------------------
# Blob Container (Filesystem)
# --------------------------------
resource "azurerm_storage_container" "container" {
  name                  = var.container_name
  storage_account_name  = azurerm_storage_account.sa.name
  container_access_type = "private"
}

# --------------------------------
# Lookup Service Principal for the App Registration
# --------------------------------
data "azuread_service_principal" "app_sp" {
  client_id = var.app_client_id
}

# --------------------------------
# RBAC: Storage Blob Data Reader
# --------------------------------
resource "azurerm_role_assignment" "blob_data_reader" {
  scope                = azurerm_storage_account.sa.id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = data.azuread_service_principal.app_sp.object_id
}

# --------------------------------
# ACL: Recursive ACLs on the focus/ directory (ADLS Gen2)
# --------------------------------
resource "azurerm_storage_data_lake_gen2_path" "focus" {
  path               = "focus"
  filesystem_name    = azurerm_storage_container.container.name
  storage_account_id = azurerm_storage_account.sa.id
  resource           = "directory"

  # Service Principal — access ACL
  ace {
    type        = "user"
    id          = data.azuread_service_principal.app_sp.object_id
    permissions = "r-x"
    scope       = "access"
  }

  # Service Principal — default ACL (inherited by new children)
  ace {
    type        = "user"
    id          = data.azuread_service_principal.app_sp.object_id
    permissions = "r-x"
    scope       = "default"
  }

  # Group — access ACL
  ace {
    type        = "group"
    permissions = "r-x"
    scope       = "access"
  }

  # Group — default ACL
  ace {
    type        = "group"
    permissions = "r-x"
    scope       = "default"
  }

  # Other — access ACL (no permissions)
  ace {
    type        = "other"
    permissions = "---"
    scope       = "access"
  }

  # Other — default ACL (no permissions)
  ace {
    type        = "other"
    permissions = "---"
    scope       = "default"
  }
}
