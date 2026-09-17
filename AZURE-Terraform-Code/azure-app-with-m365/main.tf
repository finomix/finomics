terraform {
  required_providers {
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.47"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.9"
    }
  }

}

provider "azurerm" {
  features {}
}

provider "azuread" {}

provider "time" {}

# --------------------------------
# Module: Azure AD App + Service Principal + Secret
# --------------------------------
module "azure_ad_app" {
  source = "./modules/azure_ad_app"

  application_name     = var.application_name
  secret_rotation_days = var.secret_rotation_days
}

# --------------------------------
# Module: RBAC Role Assignments across all subscriptions
# --------------------------------
module "azure_role_assignments" {
  source = "./modules/azure_role_assignments"

  service_principal_object_id = module.azure_ad_app.service_principal_object_id
}

# --------------------------------
# Module: Microsoft Graph API Permissions
# --------------------------------
module "msgraph_permissions" {
  source = "./modules/msgraph_permissions"

  service_principal_object_id = module.azure_ad_app.service_principal_object_id
}
