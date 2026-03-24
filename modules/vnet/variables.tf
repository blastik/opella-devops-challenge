variable "resource_group_name" {
  type        = string
  description = "Name of the resource group in which to create the virtual network."
}

variable "location" {
  type        = string
  description = "Azure region where resources will be deployed."
}

variable "vnet_name" {
  type        = string
  description = "Name of the virtual network."
}

variable "address_space" {
  type        = list(string)
  description = "The address space used by the virtual network."
}

variable "dns_servers" {
  type        = list(string)
  description = "List of custom DNS server IP addresses. Leave empty to use Azure-provided DNS."
  default     = []
}

variable "enable_ddos_protection" {
  type        = bool
  description = "Enable Azure DDoS Network Protection plan. Incurs additional cost."
  default     = false
}

variable "subnets" {
  type = map(object({
    address_prefix    = string
    service_endpoints = optional(list(string), [])
    nsg_rules = optional(list(object({
      name                       = string
      priority                   = number
      direction                  = string
      access                     = string
      protocol                   = string
      source_port_range          = string
      destination_port_range     = string
      source_address_prefix      = string
      destination_address_prefix = string
    })), [])
  }))
  description = "Map of subnets to create. Each subnet can optionally define NSG rules and service endpoints."
  default     = {}
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to all resources created by this module."
  default     = {}
}
