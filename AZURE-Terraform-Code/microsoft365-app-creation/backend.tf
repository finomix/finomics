terraform {
  backend "azurerm" {
    resource_group_name  = "finomics-rg"
    storage_account_name = "tfstatebucket99090"
    container_name       = "finomicscont"
    key                  = "finomics-5/terraform.tfstate"
  }
}
