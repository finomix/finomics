output "assigned_permissions" {
  description = "List of Microsoft Graph permissions assigned to the Service Principal"
  value = [
    "Directory.Read.All",
    "Group.Read.All",
    "Organization.Read.All",
    "Reports.Read.All"
  ]
}
