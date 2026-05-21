# ---------------------------------------------------------------------------
# Azure Virtual Network module — variables
# ---------------------------------------------------------------------------

variable "create_resource_group" {
  description = "Whether to create a new resource group for the virtual network. If false, an existing resource group will be used."
  type        = bool
  default     = false
}

variable "resource_group_name" {
  description = "The name of the resource group in which to create the virtual network."
  type        = string
}

variable "vnet_name" {
  description = "The name of the virtual network."
  type        = string
}

variable "location" {
  description = "The Azure region where the virtual network will be created."
  type        = string
}

variable "address_space" {
  description = "The address space(s) of the virtual network."
  type        = list(string)
}

variable "dns_servers" {
  description = "List of IP addresses of DNS servers for the virtual network."
  type        = list(string)
  default     = []
}

# ---------------------------------------------------------------------------
# Optional variables
# ---------------------------------------------------------------------------

variable "tags" {
  description = "A map of tags to assign to the resource."
  type        = map(string)
  default     = {}
}

variable "edge_zone" {
  description = "The edge zone of the virtual network."
  type        = string
  default     = null
}

variable "flow_timeout_in_minutes" {
  description = "The flow timeout in minutes for the virtual network."
  type        = number
  default     = 4
}

variable "bgp_community" {
  description = "The BGP community value for the virtual network."
  type        = string
  default     = "12076:20000"
}

variable "ddos_protection_plan" {
  type = object({
    id      = string
    enabled = bool
  })
  description = <<-EOT
    Optional DDoS protection plan block. Pass null to disable.
    id      – The ID of the DDoS Protection Plan to associate with the virtual network.
    enabled – Whether the DDoS Protection Plan is enabled for the virtual network.
    EOT
  default     = null
}

variable "subnets" {
  type = map(object({
    name                            = string
    address_prefixes                = list(string)
    service_endpoints               = optional(list(string))
    default_outbound_access_enabled = optional(bool, false)
    delegation = optional(list(object({
      name = string
      service_delegation = list(object({
        name    = string
        actions = list(string)
      }))
    })))
  }))
  description = <<-EOT
    Optional. Map of subnets to create within the virtual network.
    name              – (required) Subnet name.
    address_prefixes  – (required) Subnet CIDR list.
    service_endpoints – (optional) Azure service endpoints. Possible values include:
      Microsoft.Sql, Microsoft.Web, Microsoft.ServiceBus, Microsoft.EventHub,
      Microsoft.Storage, Microsoft.KeyVault, Microsoft.AppPlatform,
      Microsoft.ContainerRegistry, Microsoft.Cache, Microsoft.DBforMySQL,
      Microsoft.DBforPostgreSQL, Microsoft.DBforMariaDB.
    default_outbound_access_enabled – (optional) Whether to enable default outbound access. Defaults to false.
    delegation – (optional) Service delegation block with name and service_delegation entries.
    EOT
  default     = {}
}
