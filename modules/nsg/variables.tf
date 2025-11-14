variable "resource_group_name" {
  description = "Resource group where NSGs will be created."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "nsgs" {
  description = "Map of NSG configurations."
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

variable "tags" {
  description = "Tags to apply to all NSGs."
  type        = map(string)
  default     = {}
}
