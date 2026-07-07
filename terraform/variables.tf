variable "environment" {
  description = "Deployment environment name."
  type        = string
}


variable "tenant_id" {
  description = "Azure tenant ID."
  type        = string
}


variable "location" {
  description = "Azure region for the deployment."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the resource group to deploy."
  type        = string
}

variable "vnet_name" {
  description = "Virtual network name."
  type        = string
  default     = "vnet-demo"
}

variable "address_space" {
  description = "Address space for the virtual network."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_name" {
  description = "Subnet name."
  type        = string
  default     = "snet-app"
}

variable "subnet_address_prefixes" {
  description = "Address prefixes for the subnet."
  type        = list(string)
  default     = ["10.0.1.0/24"]
}

variable "nsg_name" {
  description = "Name of the network security group."
  type        = string
  default     = "nsg-app"
}

variable "vm_name" {
  description = "Name of the virtual machine."
  type        = string
  default     = "vm-demo"
}

variable "vm_size" {
  description = "VM size."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Admin username for the VM."
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "Admin password for the VM."
  type        = string
  sensitive   = true
}

variable "admin_ssh_public_key" {
  description = "SSH public key for secure VM access. Leave empty to use password auth."
  type        = string
  default     = ""
}

variable "allowed_ssh_cidrs" {
  description = "CIDR ranges allowed to reach the VM over SSH. Leave empty to disable SSH access."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to deployed resources."
  type        = map(string)
  default     = {}
}

variable "storage_account_name" {
  description = "Name of the storage account for auxiliary resources."
  type        = string
  default     = "stgdemocommon"
}

variable "storage_account_tier" {
  description = "Storage account tier."
  type        = string
  default     = "Standard"
}

variable "storage_account_replication_type" {
  description = "Storage account replication type."
  type        = string
  default     = "LRS"
}

variable "storage_enable_blob_versioning" {
  description = "Enable blob versioning for the storage account."
  type        = bool
  default     = false
}

variable "storage_blob_delete_retention_days" {
  description = "Blob soft delete retention period in days."
  type        = number
  default     = 30
}

variable "storage_container_delete_retention_days" {
  description = "Container soft delete retention period in days."
  type        = number
  default     = 30
}

variable "storage_version_delete_after_days" {
  description = "Retention period in days for old blob versions."
  type        = number
  default     = 180
}

variable "storage_public_network_access_enabled" {
  description = "Enable public network access for the storage account."
  type        = bool
  default     = false
}

variable "storage_network_default_action" {
  description = "Default action for storage account network rules."
  type        = string
  default     = "Deny"
}

variable "vm_os_disk_caching" {
  description = "Caching mode for the VM OS disk."
  type        = string
  default     = "ReadWrite"
}

variable "vm_os_disk_storage_account_type" {
  description = "Storage account type for the VM OS disk."
  type        = string
  default     = "Standard_LRS"
}

variable "vm_source_image_publisher" {
  description = "Publisher for the VM source image."
  type        = string
  default     = "Canonical"
}

variable "vm_source_image_offer" {
  description = "Offer for the VM source image."
  type        = string
  default     = "0001-com-ubuntu-server-jammy"
}

variable "vm_source_image_sku" {
  description = "SKU for the VM source image."
  type        = string
  default     = "22_04-lts-gen2"
}

variable "vm_source_image_version" {
  description = "Version for the VM source image."
  type        = string
  default     = "latest"
}

variable "app_service_plan_sku" {
  description = "SKU for the Azure App Service plan."
  type        = string
  default     = "S1"
}

variable "deploy_web_stack" {
  description = "Whether to deploy App Service Plan, Web App, and related monitoring resources."
  type        = bool
  default     = true
}

variable "app_service_plan_worker_count" {
  description = "Worker count for App Service Plan dedicated SKUs. Ignored for F1/D1."
  type        = number
  default     = 1
}

variable "app_service_zone_balancing_enabled" {
  description = "Enable zone balancing for App Service Plan. Keep false unless selected SKU supports zone redundancy."
  type        = bool
  default     = false
}

variable "mysql_admin_username" {
  description = "Admin username for Azure Database for MySQL Flexible Server."
  type        = string
  default     = "mysqladmin"
}

variable "mysql_admin_password" {
  description = "Admin password for Azure Database for MySQL Flexible Server."
  type        = string
  sensitive   = true
}

variable "mysql_sku_name" {
  description = "SKU name for MySQL Flexible Server."
  type        = string
  default     = "B_Standard_B1ms"
}

variable "monitor_email_receiver" {
  description = "Email address used for Azure Monitor alerts."
  type        = string
  default     = "gudidurgaprasad@gmail.com"
}

variable "key_vault_name" {
  description = "Name of the Azure Key Vault."
  type        = string
  default     = "kv-demo"
}

variable "key_vault_enable_rbac_authorization" {
  description = "Enable RBAC authorization for Key Vault data plane. If false, deployer access policy is used."
  type        = bool
  default     = false
}

variable "key_vault_create_rbac_role_assignment" {
  description = "Whether Terraform should create the Key Vault data-plane RBAC role assignment for the current principal when RBAC auth is enabled."
  type        = bool
  default     = true
}

variable "key_vault_manage_mysql_admin_secret" {
  description = "Whether Terraform should create/manage the mysql-admin-password secret in Key Vault."
  type        = bool
  default     = true
}

variable "enable_private_endpoint" {
  description = "Whether to create a private endpoint for the MySQL server."
  type        = bool
  default     = true
}

variable "private_endpoint_subnet_id" {
  description = "Subnet ID for the private endpoint. Leave empty to skip private endpoint creation."
  type        = string
  default     = ""
}
