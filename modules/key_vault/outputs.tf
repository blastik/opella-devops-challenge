# ---------------------------------------------------------------------------
# Azure Key Vault module — outputs
# ---------------------------------------------------------------------------

output "id" {
  description = "The ID of the Key Vault."
  value       = try(azurerm_key_vault.kv[0].id, null)
}

output "name" {
  description = "The name of the Key Vault."
  value       = try(azurerm_key_vault.kv[0].name, null)
}

output "vault_uri" {
  description = "The URI of the Key Vault used to interact with the vault."
  value       = try(azurerm_key_vault.kv[0].vault_uri, null)
}

output "resource_group_name" {
  description = "The resource group in which the Key Vault is created."
  value       = try(azurerm_key_vault.kv[0].resource_group_name, null)
}

output "location" {
  description = "The Azure region where the Key Vault is created."
  value       = try(azurerm_key_vault.kv[0].location, null)
}

output "tenant_id" {
  description = "The tenant ID of the Key Vault."
  value       = try(azurerm_key_vault.kv[0].tenant_id, null)
}

output "sku_name" {
  description = "The SKU name of the Key Vault."
  value       = try(azurerm_key_vault.kv[0].sku_name, null)
}

output "secret_ids" {
  description = "Map of secret names to their IDs in the Key Vault."
  value = {
    for name, secret in azurerm_key_vault_secret.secrets :
    name => secret.id
  }
  sensitive = true
}

output "resource" {
  description = "The complete Key Vault resource object."
  value       = try(azurerm_key_vault.kv[0], null)
  sensitive   = true
}

output "kv" {
  description = "The Key Vault resource created in Azure."
  value       = azurerm_key_vault.kv
}
