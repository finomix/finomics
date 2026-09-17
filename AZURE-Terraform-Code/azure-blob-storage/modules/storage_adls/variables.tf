variable "resource_group_name" {
  description = "Name of the Azure Resource Group to create"
  type        = string
}

variable "location" {
  description = "Azure region for all resources (e.g. eastus, westeurope)"
  type        = string
}

variable "storage_account_name" {
  description = "Name of the Storage Account — must be globally unique, lowercase, 3-24 alphanumeric characters"
  type        = string
}

variable "container_name" {
  description = "Name of the Blob container (ADLS Gen2 filesystem)"
  type        = string
}

variable "app_client_id" {
  description = "Client ID (Application ID) of the App Registration for RBAC and ACL assignment"
  type        = string
}
