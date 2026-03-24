variable "project" {
  type        = string
  description = "Project name used in resource naming."
  default     = "opella"
}

variable "environment" {
  type        = string
  description = "Environment name (e.g. dev, prod)."
  default     = "dev"
}

variable "location" {
  type        = string
  description = "Azure region for resource deployment."
  default     = "eastus"
}

variable "vnet_address_space" {
  type        = list(string)
  description = "Address space for the virtual network."
  default     = ["10.0.0.0/16"]
}

variable "subnet_app_prefix" {
  type        = string
  description = "Address prefix for the application subnet."
  default     = "10.0.1.0/24"
}

variable "subnet_data_prefix" {
  type        = string
  description = "Address prefix for the data subnet."
  default     = "10.0.2.0/24"
}

variable "vm_size" {
  type        = string
  description = "Size of the virtual machine."
  default     = "Standard_B1s"
}

variable "vm_admin_username" {
  type        = string
  description = "Admin username for the virtual machine."
  default     = "azureuser"
}

variable "vm_ssh_public_key" {
  type        = string
  description = "SSH public key for VM admin access. Set via TF_VAR_vm_ssh_public_key or -var."
  sensitive   = true
}

variable "tags" {
  type        = map(string)
  description = "Additional tags to apply to all resources."
  default = {
    CostCenter = "Engineering"
  }
}
