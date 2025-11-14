variable "name" {
  description = "Name of the virtual machine."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the VM."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID where the NIC will be placed."
  type        = string
}

variable "admin_username" {
  description = "Admin username for the VM."
  type        = string
}

variable "admin_password" {
  description = "Admin password for the VM."
  type        = string
  sensitive   = true
}

variable "vm_size" {
  description = "Size of the VM."
  type        = string
  default     = "Standard_B2s"
}

variable "tags" {
  description = "Tags to apply to VM and NIC."
  type        = map(string)
  default     = {}
}
