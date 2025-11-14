output "nsg_ids" {
  description = "Map of NSG logical keys to IDs."
  value       = { for k, n in azurerm_network_security_group.this : k => n.id }
}
