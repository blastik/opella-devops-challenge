variable "name" {
  description = "Name of the storage account."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group where the storage account will be created."
  type        = string
}

variable "location" {
  description = "Azure region for the storage account."
  type        = string
}

variable "account_tier" {
  description = "Storage account tier."
  type        = string
  default     = "Standard"
}

variable "account_replication_type" {
  description = "Storage account replication type."
  type        = string
  default     = "LRS"
}

variable "tags" {
  description = "Tags to apply to the storage account."
  type        = map(string)
  default     = {}
}

variable "enable_blob_versioning" {
  description = "Enable blob versioning for recovery scenarios (recommended for Terraform state storage)."
  type        = bool
  default     = false
}

variable "blob_delete_retention_days" {
  description = "Soft delete retention period (days) for blob objects."
  type        = number
  default     = 30
}

variable "container_delete_retention_days" {
  description = "Soft delete retention period (days) for blob containers."
  type        = number
  default     = 30
}

variable "version_delete_after_days" {
  description = "Days to retain old blob versions before automatic cleanup."
  type        = number
  default     = 180
}

variable "public_network_access_enabled" {
  description = "Enable public network access for the storage account."
  type        = bool
  default     = false
}

variable "network_default_action" {
  description = "Default network rule action for storage account. Use Allow for GitHub-hosted runner backend access."
  type        = string
  default     = "Deny"
}
