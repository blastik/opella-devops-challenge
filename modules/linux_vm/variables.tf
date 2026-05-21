# ---------------------------------------------------------------------------
# Linux Virtual Machine module — variables
# ---------------------------------------------------------------------------

variable "create_vm" {
  description = "Whether to create the Linux virtual machine and its network interface."
  type        = bool
  default     = false
}

variable "vm_name" {
  description = "The name of the Linux virtual machine."
  type        = string
  default     = null
  validation {
    condition     = !var.create_vm || (var.vm_name != null && can(regex("^[A-Za-z0-9-]{1,64}$", var.vm_name)))
    error_message = "Virtual machine name must be 1-64 characters and contain only letters, numbers, and hyphens."
  }
}

variable "resource_group_name" {
  description = "The name of the resource group in which to create the Linux virtual machine."
  type        = string
}

variable "location" {
  description = "The Azure region where the Linux virtual machine will be created."
  type        = string
}

variable "subnet_id" {
  description = "The ID of the subnet where the Linux virtual machine network interface will be created."
  type        = string
  default     = null
  validation {
    condition     = !var.create_vm || var.subnet_id != null
    error_message = "A subnet ID must be provided when create_vm is true."
  }
}

variable "admin_username" {
  description = "The admin username for the Linux virtual machine."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "The SSH public key used to access the Linux virtual machine."
  type        = string
  default     = null
  sensitive   = true
  validation {
    condition     = var.admin_ssh_public_key == null || can(regex("^(ssh-rsa|ssh-ed25519) ", var.admin_ssh_public_key))
    error_message = "An SSH public key starting with ssh-rsa or ssh-ed25519 must be provided when create_vm is true."
  }
}

variable "admin_ssh_public_key_secret" {
  type = object({
    name         = string
    key_vault_id = string
  })
  description = <<-EOT
    Optional. An existing Key Vault secret that contains the SSH public key used to access the Linux virtual machine.
    name         – (required) The name of the Key Vault secret.
    key_vault_id – (required) The ID of the existing Key Vault.
    EOT
  default     = null
}

# ---------------------------------------------------------------------------
# Optional variables
# ---------------------------------------------------------------------------

variable "vm_size" {
  description = "The size of the Linux virtual machine."
  type        = string
  default     = "Standard_B1s"
}

variable "computer_name" {
  description = "The computer name assigned inside the Linux virtual machine."
  type        = string
  default     = null
}

variable "zone" {
  description = "The availability zone for the Linux virtual machine."
  type        = string
  default     = null
}

variable "enable_public_ip" {
  description = "Whether to create and attach a public IP address to the network interface."
  type        = bool
  default     = false
}

variable "public_ip_allocation_method" {
  description = "The allocation method for the public IP address."
  type        = string
  default     = "Static"
  validation {
    condition     = contains(["Static", "Dynamic"], var.public_ip_allocation_method)
    error_message = "Public IP allocation method must be either Static or Dynamic."
  }
}

variable "public_ip_sku" {
  description = "The SKU of the public IP address."
  type        = string
  default     = "Standard"
  validation {
    condition     = contains(["Basic", "Standard"], var.public_ip_sku)
    error_message = "Public IP SKU must be either Basic or Standard."
  }
}

variable "enable_network_security_group" {
  description = "Whether to create and associate a network security group with the network interface."
  type        = bool
  default     = true
}

variable "security_rules" {
  type = list(object({
    name                                       = string
    priority                                   = number
    direction                                  = string
    access                                     = string
    protocol                                   = string
    source_port_range                          = optional(string, "*")
    source_port_ranges                         = optional(list(string))
    destination_port_range                     = optional(string, "*")
    destination_port_ranges                    = optional(list(string))
    source_address_prefix                      = optional(string, "*")
    source_address_prefixes                    = optional(list(string))
    destination_address_prefix                 = optional(string, "*")
    destination_address_prefixes               = optional(list(string))
    source_application_security_group_ids      = optional(list(string))
    destination_application_security_group_ids = optional(list(string))
    description                                = optional(string)
  }))
  description = <<-EOT
    Optional. Network security rules for the VM network security group.
    name  – (required) Rule name.
    direction, access, protocol, priority – (required) Rule properties.
    EOT
  default     = []
}

variable "accelerated_networking_enabled" {
  description = "Whether accelerated networking is enabled for the network interface."
  type        = bool
  default     = false
}

variable "ip_forwarding_enabled" {
  description = "Whether IP forwarding is enabled for the network interface."
  type        = bool
  default     = false
}

variable "private_ip_address_allocation" {
  description = "The private IP address allocation method for the network interface."
  type        = string
  default     = "Dynamic"
  validation {
    condition     = contains(["Dynamic", "Static"], var.private_ip_address_allocation)
    error_message = "Private IP address allocation must be either Dynamic or Static."
  }
}

variable "private_ip_address" {
  description = "The static private IP address for the network interface."
  type        = string
  default     = null
}

variable "identity" {
  type = object({
    type         = optional(string, "SystemAssigned")
    identity_ids = optional(list(string), [])
  })
  description = <<-EOT
    Optional. Managed identity configuration for the Linux virtual machine.
    type         – Identity type: SystemAssigned, UserAssigned, or SystemAssigned, UserAssigned.
    identity_ids – (optional) User-assigned identity resource IDs.
    EOT
  default     = null
}

variable "custom_data" {
  description = "Custom cloud-init data for the Linux virtual machine (base64-encoded by the module)."
  type        = string
  default     = null
  sensitive   = true
}

variable "boot_diagnostics_storage_account_uri" {
  description = "The storage account URI for boot diagnostics. Null uses Azure-managed boot diagnostics."
  type        = string
  default     = null
}

variable "encryption_at_host_enabled" {
  description = "Whether host-based encryption is enabled for the Linux virtual machine."
  type        = bool
  default     = false
}

variable "source_image_reference" {
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  description = <<-EOT
    Optional. Source image reference for the Linux virtual machine.
    publisher – The publisher of the image.
    offer     – The offer of the image.
    sku       – The SKU of the image.
    version   – The version of the image.
    EOT
  default = {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}

variable "os_disk" {
  type = object({
    caching              = optional(string, "ReadWrite")
    storage_account_type = optional(string, "Standard_LRS")
    disk_size_gb         = optional(number)
  })
  description = <<-EOT
    Optional. OS disk configuration for the Linux virtual machine.
    caching              – OS disk caching type.
    storage_account_type – Storage account type for the OS disk.
    disk_size_gb         – OS disk size in GB.
    EOT
  default     = {}
}

variable "data_disks" {
  type = map(object({
    lun                  = number
    disk_size_gb         = number
    storage_account_type = optional(string, "Standard_LRS")
    caching              = optional(string, "ReadWrite")
    create_option        = optional(string, "Empty")
  }))
  description = <<-EOT
    Optional. Managed data disks to create and attach to the Linux virtual machine.
    lun          – (required) Logical unit number for the data disk.
    disk_size_gb – (required) Size of the data disk in GB.
    EOT
  default     = {}
}

variable "tags" {
  description = "A map of tags to assign to the resource."
  type        = map(string)
  default     = {}
}
