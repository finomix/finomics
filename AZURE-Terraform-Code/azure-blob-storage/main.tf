terraform {
  required_providers {
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.0"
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

# --------------------------------
# Module: ADLS Gen2 Storage + ACLs
# --------------------------------
module "storage_adls" {
  source = "./modules/storage_adls"

  resource_group_name  = var.resource_group_name
  location             = var.location
  storage_account_name = var.storage_account_name
  container_name       = var.container_name
  app_client_id        = var.app_client_id
}
