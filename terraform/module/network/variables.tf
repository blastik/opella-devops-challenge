variable "resource_group_name" {
  description = "Name of the existing resource group where the resources will be created."
  type        = string
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "eastus"
}

variable "vnet_name" {
  description = "Name of the virtual network."
  type        = string
  default     = "vnet-demo"
}

variable "address_space" {
  description = "Address space for the virtual network."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_name" {
  description = "Name of the subnet."
  type        = string
  default     = "subnet-demo"
}

variable "subnet_address_prefixes" {
  description = "Address prefixes for the subnet."
  type        = list(string)
  default     = ["10.0.1.0/24"]
}

variable "nsg_name" {
  description = "Name of the network security group."
  type        = string
  default     = "nsg-demo"
}

variable "vm_name" {
  description = "Name of the virtual machine."
  type        = string
  default     = "vm-demo"
}

variable "vm_size" {
  description = "Size of the Azure VM."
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
  description = "SSH public key for secure VM access."
  type        = string
  default     = ""
}

variable "allowed_ssh_cidrs" {
  description = "CIDR ranges allowed to reach the VM over SSH."
  type        = list(string)
  default     = []
}

variable "os_disk_caching" {
  description = "Caching mode for the OS disk."
  type        = string
  default     = "ReadWrite"
}

variable "os_disk_storage_account_type" {
  description = "Storage account type for the OS disk."
  type        = string
  default     = "Standard_LRS"
}

variable "source_image_publisher" {
  description = "Image publisher for the VM."
  type        = string
  default     = "Canonical"
}

variable "source_image_offer" {
  description = "Image offer for the VM."
  type        = string
  default     = "0001-com-ubuntu-server-jammy"
}

variable "source_image_sku" {
  description = "Image SKU for the VM."
  type        = string
  default     = "22_04-lts-gen2"
}

variable "source_image_version" {
  description = "Image version for the VM."
  type        = string
  default     = "latest"
}

variable "tags" {
  description = "Tags to apply to all resources in this module."
  type        = map(string)
  default     = {}
}
