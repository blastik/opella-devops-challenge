# ---------------------------------------------------------------------------
# Azure Key Vault module — variables
# ---------------------------------------------------------------------------

variable "create_key_vault" {
  description = "Whether to create the key vault and its child resources."
  type        = bool
  default     = false
}

variable "key_vault_name" {
  description = "The name of the key vault."
  type        = string
  default     = null
  validation {
    condition     = !var.create_key_vault || (var.key_vault_name != null && can(regex("^[a-z0-9-]{3,24}$", var.key_vault_name)))
    error_message = "Key Vault name must be 3-24 characters and contain only lowercase letters, numbers, and hyphens."
  }
}

variable "resource_group_name" {
  description = "The name of the resource group in which to create the key vault."
  type        = string
}

variable "location" {
  description = "The Azure region where the key vault will be created."
  type        = string
}

# ---------------------------------------------------------------------------
# Optional variables
# ---------------------------------------------------------------------------

variable "sku_name" {
  description = "The SKU name of the key vault."
  type        = string
  default     = "standard"
  validation {
    condition     = contains(["standard", "premium"], var.sku_name)
    error_message = "SKU must be either 'standard' or 'premium'."
  }
}

variable "enabled_for_deployment" {
  description = "Whether the key vault is accessible to Azure virtual machines for deployment."
  type        = bool
  default     = true
}

variable "enabled_for_disk_encryption" {
  description = "Whether the key vault is accessible for Azure Disk Encryption."
  type        = bool
  default     = true
}

variable "enabled_for_template_deployment" {
  description = "Whether the key vault is accessible to Azure Resource Manager for template deployments."
  type        = bool
  default     = true
}

variable "purge_protection_enabled" {
  description = "Whether purge protection is enabled for the key vault."
  type        = bool
  default     = true
}

variable "soft_delete_retention_days" {
  description = "The number of days to retain deleted key vault items."
  type        = number
  default     = 90
  validation {
    condition     = var.soft_delete_retention_days >= 7 && var.soft_delete_retention_days <= 90
    error_message = "Soft delete retention days must be between 7 and 90."
  }
}

variable "access_policies" {
  type = list(object({
    object_id               = string
    key_permissions         = optional(list(string), [])
    secret_permissions      = optional(list(string), [])
    certificate_permissions = optional(list(string), [])
  }))
  description = <<-EOT
    Optional. Access policies to create for the key vault.
    object_id               – (required) Object ID of the user, service principal, or security group.
    key_permissions         – (optional) Key permissions.
    secret_permissions      – (optional) Secret permissions.
    certificate_permissions – (optional) Certificate permissions.
    EOT
  default     = []
}

variable "network_rules" {
  type = object({
    bypass                     = optional(string, "AzureServices")
    default_action             = optional(string, "Allow")
    ip_rules                   = optional(list(string), [])
    virtual_network_subnet_ids = optional(list(string), [])
  })
  description = <<-EOT
    Optional. Network rules applied to the key vault.
    bypass                     – (optional) Traffic allowed to bypass rules: 'AzureServices' or 'None'.
    default_action             – (optional) Default action when no rule matches: 'Allow' or 'Deny'.
    ip_rules                   – (optional) Public IP addresses or CIDR ranges allowed to access the vault.
    virtual_network_subnet_ids – (optional) Subnet IDs allowed to access the vault.
    EOT
  default     = {}
}

variable "secrets" {
  description = "A map of secret names and values to create in the key vault."
  type        = map(string)
  default     = null
  sensitive   = true
}

variable "create_managed_identity_policy" {
  description = "Whether to create a default access policy for the current managed identity."
  type        = bool
  default     = true
}

variable "tags" {
  description = "A map of tags to assign to the key vault."
  type        = map(string)
  default     = {}
}
