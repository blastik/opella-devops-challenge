output "vnet_id" {
  description = "ID of the virtual network."
  value       = azurerm_virtual_network.this.id
}

output "subnet_id" {
  description = "ID of the subnet."
  value       = azurerm_subnet.this.id
}

output "nsg_id" {
  description = "ID of the network security group."
  value       = azurerm_network_security_group.this.id
}

output "vm_id" {
  description = "ID of the virtual machine."
  value       = azurerm_linux_virtual_machine.this.id
}

output "vm_private_ip" {
  description = "Private IP address assigned to the VM."
  value       = azurerm_network_interface.this.private_ip_address
}

output "vm_public_ip" {
  description = "Public IP address assigned to the VM."
  value       = azurerm_public_ip.this.ip_address
}
