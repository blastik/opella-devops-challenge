output "vnet_id" {
  description = "The ID of the virtual network."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "The name of the virtual network."
  value       = azurerm_virtual_network.this.name
}

output "vnet_address_space" {
  description = "The address space of the virtual network."
  value       = azurerm_virtual_network.this.address_space
}

output "subnet_ids" {
  description = "Map of subnet names to their IDs."
  value       = { for name, subnet in azurerm_subnet.this : name => subnet.id }
}

output "subnet_address_prefixes" {
  description = "Map of subnet names to their address prefixes."
  value       = { for name, subnet in azurerm_subnet.this : name => subnet.address_prefixes[0] }
}

output "nsg_ids" {
  description = "Map of subnet names to their associated NSG IDs (only for subnets with NSG rules)."
  value       = { for name, nsg in azurerm_network_security_group.this : name => nsg.id }
}
