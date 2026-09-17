terraform {
  required_providers {
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.47"
    }
  }

}

provider "azuread" {}

# --------------------------------
# Module: M365 Graph Permissions (Existing App)
# --------------------------------
module "m365_permissions" {
  source = "./modules/m365_permissions"

  app_display_name = var.app_display_name
}
