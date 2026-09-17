output "subscription_ids" {
  description = "List of subscription IDs that roles were assigned to"
  value       = [for s in data.azurerm_subscriptions.all.subscriptions : s.subscription_id]
}
