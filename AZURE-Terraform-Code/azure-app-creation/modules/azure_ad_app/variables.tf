variable "application_name" {
  description = "The display name of the Azure AD application"
  type        = string
}

variable "secret_rotation_days" {
  description = "Number of days after which the application secret rotates"
  type        = number
  default     = 730
}
