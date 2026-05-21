# ---------------------------------------------------------------------------
# Azure Key Vault module — main
# ---------------------------------------------------------------------------

data "azurerm_client_config" "current" {
  count = var.create_key_vault ? 1 : 0
}

resource "azurerm_key_vault" "kv" {
  count = var.create_key_vault ? 1 : 0

  name                            = var.key_vault_name
  location                        = var.location
  resource_group_name             = var.resource_group_name
  enabled_for_deployment          = var.enabled_for_deployment
  enabled_for_disk_encryption     = var.enabled_for_disk_encryption
  enabled_for_template_deployment = var.enabled_for_template_deployment
  tenant_id                       = data.azurerm_client_config.current[0].tenant_id
  sku_name                        = var.sku_name
  purge_protection_enabled        = var.purge_protection_enabled
  soft_delete_retention_days      = var.soft_delete_retention_days

  dynamic "network_acls" {
    for_each = var.network_rules != null ? { kv = var.network_rules } : {}
    content {
      default_action             = network_acls.value.default_action
      bypass                     = network_acls.value.bypass
      virtual_network_subnet_ids = network_acls.value.virtual_network_subnet_ids
      ip_rules                   = network_acls.value.ip_rules
    }
  }

  tags = var.tags

  lifecycle {
    ignore_changes = [access_policy]
  }
}

# Secrets — created from the secrets map when Key Vault is enabled.
resource "azurerm_key_vault_secret" "secrets" {
  for_each     = var.create_key_vault ? toset(var.secrets != null ? keys(nonsensitive(var.secrets)) : []) : toset([])
  name         = each.key
  value        = var.secrets[each.key]
  key_vault_id = azurerm_key_vault.kv[0].id

  depends_on = [azurerm_key_vault.kv]
}

# Access policies — created from the access_policies list when Key Vault is enabled.
resource "azurerm_key_vault_access_policy" "access_policies" {
  for_each = var.create_key_vault ? {
    for policy in var.access_policies : policy.object_id => policy
  } : {}

  key_vault_id = azurerm_key_vault.kv[0].id
  tenant_id    = data.azurerm_client_config.current[0].tenant_id
  object_id    = each.value.object_id

  key_permissions         = each.value.key_permissions
  secret_permissions      = each.value.secret_permissions
  certificate_permissions = each.value.certificate_permissions
}

# Default access policy for the workload's managed identity.
resource "azurerm_key_vault_access_policy" "managed_identity" {
  count        = var.create_key_vault && var.create_managed_identity_policy ? 1 : 0
  key_vault_id = azurerm_key_vault.kv[0].id
  tenant_id    = data.azurerm_client_config.current[0].tenant_id
  object_id    = data.azurerm_client_config.current[0].object_id

  key_permissions = [
    "Get", "List", "Create", "Delete", "Update",
  ]

  secret_permissions = [
    "Get", "List", "Set", "Delete", "Recover", "Backup", "Restore",
  ]

  certificate_permissions = [
    "Get", "List", "Create", "Delete", "Update", "Import",
  ]
}
