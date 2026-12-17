output "id" {
  value       = azurerm_key_vault.key_vault.id
  description = "Key Vault Id"
}

output "name" {
  value       = azurerm_key_vault.key_vault.name
  description = "Key Vault Id"
}

output "vault_uri" {
  value       = azurerm_key_vault.key_vault.vault_uri
  description = "Key Vault URI"
}

output "resource_group_name" {
  value       = azurerm_key_vault.key_vault.resource_group_name
  description = "Key Vault"
}


