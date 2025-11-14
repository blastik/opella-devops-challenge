variable "env" {
  type        = string
  description = "Environment name (e.g., dev, prod)."
}

variable "region" {
  type        = string
  description = "Azure region."
}

variable "app" {
  type        = string
  description = "Application name."
}

variable "vnet_address_space" {
  type        = list(string)
  description = "Address space for the VNet."
}

variable "subnets" {
  description = "Map of subnet configurations."
  type = map(object({
    address_prefixes = list(string)
  }))
}

variable "nsgs" {
  description = "Map of NSG configurations for this environment."
  type = map(object({
    name = string
    security_rules = list(object({
      name                       = string
      priority                   = number
      direction                  = string
      access                     = string
      protocol                   = string
      source_port_range          = string
      destination_port_range     = string
      source_address_prefix      = string
      destination_address_prefix = string
    }))
  }))
}

variable "admin_username" {
  type        = string
  description = "Admin username for the dev VM."
  default     = "devops"
}

variable "admin_password" {
  type        = string
  sensitive   = true
  description = "Admin password for the VM."
}
