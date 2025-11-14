output "vnet_name" {
  value       = module.vnet.vnet_name
  description = "VNet name in the prod environment."
}

output "subnet_ids" {
  value       = module.vnet.subnet_ids
  description = "Subnet IDs in the prod environment."
}

output "vm_name" {
  value       = module.vm.vm_name
  description = "Name of the prod VM."
}

output "vm_private_ip" {
  value       = module.vm.private_ip_address
  description = "Private IP address of the prod VM."
}
