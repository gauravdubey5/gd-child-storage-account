output "storage_accounts" {
  description = "The created Storage Accounts."
  value       = azurerm_storage_account.storage_accounts
  sensitive   = true
}

output "storage_account_ids" {
  description = "Map of Storage Account IDs."
  value       = { for k, v in azurerm_storage_account.storage_accounts : k => v.id }
}

output "storage_containers" {
  description = "The created Storage Containers."
  value       = azurerm_storage_container.containers
}
