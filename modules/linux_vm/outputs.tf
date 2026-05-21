# ---------------------------------------------------------------------------
# Linux Virtual Machine module — outputs
# ---------------------------------------------------------------------------

output "id" {
  description = "The ID of the Linux virtual machine."
  value       = try(azurerm_linux_virtual_machine.vm[0].id, null)
}

output "name" {
  description = "The name of the Linux virtual machine."
  value       = try(azurerm_linux_virtual_machine.vm[0].name, null)
}

output "private_ip_address" {
  description = "The private IP address of the Linux virtual machine network interface."
  value       = try(azurerm_network_interface.nic[0].private_ip_address, null)
}

output "public_ip_address" {
  description = "The public IP address of the Linux virtual machine. Returns null when public IP creation is disabled."
  value       = try(azurerm_public_ip.pip[0].ip_address, null)
}

output "network_interface_id" {
  description = "The ID of the Linux virtual machine network interface."
  value       = try(azurerm_network_interface.nic[0].id, null)
}

output "network_security_group_id" {
  description = "The ID of the network security group associated with the Linux virtual machine network interface."
  value       = try(azurerm_network_security_group.nsg[0].id, null)
}

output "principal_id" {
  description = "The principal ID of the Linux virtual machine managed identity."
  value       = try(azurerm_linux_virtual_machine.vm[0].identity[0].principal_id, null)
}

output "data_disk_ids" {
  description = "A map of data disk keys to managed disk IDs."
  value       = { for key, disk in azurerm_managed_disk.data_disks : key => disk.id }
}

output "vm" {
  description = "The Linux virtual machine resource created in Azure."
  value       = azurerm_linux_virtual_machine.vm
}

output "nic" {
  description = "The network interface resource created in Azure."
  value       = azurerm_network_interface.nic
}

output "nsg" {
  description = "The network security group resource created in Azure."
  value       = azurerm_network_security_group.nsg
}
