# ---------------------------------------------------------------------------
# Azure Virtual Network module — outputs
# ---------------------------------------------------------------------------

output "vnet" {
  description = "The virtual network resource created in Azure."
  value       = azurerm_virtual_network.vnet
}

output "id" {
  description = "The ID of the virtual network."
  value       = azurerm_virtual_network.vnet.id
}

output "name" {
  description = "The name of the virtual network."
  value       = azurerm_virtual_network.vnet.name
}

output "location" {
  description = "The location of the virtual network."
  value       = azurerm_virtual_network.vnet.location
}

output "resource_group_name" {
  description = "The resource group in which the virtual network is created."
  value       = azurerm_virtual_network.vnet.resource_group_name
}

output "resource" {
  description = "The complete virtual network resource object."
  value       = azurerm_virtual_network.vnet
  sensitive   = true
}

output "subnet" {
  description = "The subnets created within the virtual network."
  value       = azurerm_subnet.subnet
}

output "subnet_ids_by_key" {
  description = "A map of subnet keys to their ID, name, and address prefixes."
  value = {
    for key, subnet in var.subnets : key => {
      id               = azurerm_subnet.subnet[key].id
      name             = azurerm_subnet.subnet[key].name
      address_prefixes = azurerm_subnet.subnet[key].address_prefixes
    }
  }
}

output "map_subnet_ids" {
  description = "A map of subnet names to their IDs."
  value       = { for s in azurerm_subnet.subnet : s.name => s.id }
}

output "subnets_with_service_endpoints" {
  description = "Subnet names that have service endpoints configured."
  value       = [for s in azurerm_subnet.subnet : s.name if length(coalesce(s.service_endpoints, [])) > 0]
}

output "subnets_with_default_outbound_access_enabled" {
  description = "Subnet names that have default outbound access enabled."
  value       = [for s in azurerm_subnet.subnet : s.name if s.default_outbound_access_enabled]
}

output "rg" {
  description = "The resource group created by this module (empty when create_resource_group is false)."
  value       = azurerm_resource_group.rg
}
