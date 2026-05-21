module "azure_vnet" {
  source = "./modules/azure_vnet"

  # ToDo
  resource_group_name = var.required.resource_group_name
  vnet_name           = var.required.vnet_name
  location            = var.required.location
  address_space       = var.required.address_space

  # Optional
  create_resource_group   = var.optional.create_resource_group
  dns_servers             = var.optional.dns_servers
  edge_zone               = var.optional.edge_zone
  flow_timeout_in_minutes = var.optional.flow_timeout_in_minutes
  bgp_community           = var.optional.bgp_community
  ddos_protection_plan    = var.optional.ddos_protection_plan
  subnets                 = var.optional.subnets
  tags                    = var.optional.tags
}

module "azure_key_vault" {
  source = "./modules/key_vault"

  # ToDo
  create_key_vault = var.optional.create_key_vault
  key_vault_name   = try(var.optional.key_vault.key_vault_name, null)

  # Optional
  resource_group_name             = var.required.resource_group_name
  location                        = var.required.location
  sku_name                        = try(var.optional.key_vault.sku_name, "standard")
  enabled_for_deployment          = try(var.optional.key_vault.enabled_for_deployment, true)
  enabled_for_disk_encryption     = try(var.optional.key_vault.enabled_for_disk_encryption, true)
  enabled_for_template_deployment = try(var.optional.key_vault.enabled_for_template_deployment, true)
  purge_protection_enabled        = try(var.optional.key_vault.purge_protection_enabled, true)
  soft_delete_retention_days      = try(var.optional.key_vault.soft_delete_retention_days, 90)
  access_policies                 = try(var.optional.key_vault.access_policies, [])
  network_rules                   = try(var.optional.key_vault.network_rules, {})
  secrets                         = try(var.optional.key_vault.secrets, null)
  create_managed_identity_policy  = try(var.optional.key_vault.create_managed_identity_policy, true)
  tags                            = var.optional.tags

  depends_on = [module.azure_vnet]
}

module "linux_vm" {
  source = "./modules/linux_vm"

  # ToDo
  create_vm           = var.optional.create_vm
  vm_name             = try(var.optional.vm.vm_name, null)
  resource_group_name = var.required.resource_group_name
  location            = var.required.location
  subnet_id           = try(module.azure_vnet.subnet_ids_by_key[var.optional.vm.subnet_key].id, null)

  # Optional
  admin_username                       = try(var.optional.vm.admin_username, "azureuser")
  admin_ssh_public_key                 = try(var.optional.vm.admin_ssh_public_key, null)
  admin_ssh_public_key_secret          = try(var.optional.vm.admin_ssh_public_key_secret, null)
  vm_size                              = try(var.optional.vm.vm_size, "Standard_B1s")
  computer_name                        = try(var.optional.vm.computer_name, null)
  zone                                 = try(var.optional.vm.zone, null)
  enable_public_ip                     = try(var.optional.vm.enable_public_ip, false)
  public_ip_allocation_method          = try(var.optional.vm.public_ip_allocation_method, "Static")
  public_ip_sku                        = try(var.optional.vm.public_ip_sku, "Standard")
  enable_network_security_group        = try(var.optional.vm.enable_network_security_group, true)
  security_rules                       = try(var.optional.vm.security_rules, [])
  accelerated_networking_enabled       = try(var.optional.vm.accelerated_networking_enabled, false)
  ip_forwarding_enabled                = try(var.optional.vm.ip_forwarding_enabled, false)
  private_ip_address_allocation        = try(var.optional.vm.private_ip_address_allocation, "Dynamic")
  private_ip_address                   = try(var.optional.vm.private_ip_address, null)
  identity                             = try(var.optional.vm.identity, null)
  custom_data                          = try(var.optional.vm.custom_data, null)
  boot_diagnostics_storage_account_uri = try(var.optional.vm.boot_diagnostics_storage_account_uri, null)
  encryption_at_host_enabled           = try(var.optional.vm.encryption_at_host_enabled, false)
  source_image_reference               = try(var.optional.vm.source_image_reference, null)
  os_disk                              = try(var.optional.vm.os_disk, {})
  data_disks                           = try(var.optional.vm.data_disks, {})
  tags                                 = var.optional.tags

  depends_on = [module.azure_vnet]
}

# ---------------------------------------------------------------------------
# Root-level outputs
# ---------------------------------------------------------------------------

output "vnet_id" {
  description = "The ID of the virtual network."
  value       = module.azure_vnet.id
}

output "vnet_name" {
  description = "The name of the virtual network."
  value       = module.azure_vnet.name
}

output "resource_group_name" {
  description = "The resource group name used by the deployment."
  value       = module.azure_vnet.resource_group_name
}

output "subnet_ids" {
  description = "A map of subnet names to their IDs."
  value       = module.azure_vnet.map_subnet_ids
}

output "key_vault_id" {
  description = "The ID of the key vault. Returns null when key vault creation is disabled."
  value       = module.azure_key_vault.id
}

output "key_vault_name" {
  description = "The name of the key vault. Returns null when key vault creation is disabled."
  value       = module.azure_key_vault.name
}

output "vm_id" {
  description = "The ID of the Linux virtual machine. Returns null when VM creation is disabled."
  value       = module.linux_vm.id
}

output "vm_name" {
  description = "The name of the Linux virtual machine. Returns null when VM creation is disabled."
  value       = module.linux_vm.name
}

output "vm_private_ip_address" {
  description = "The private IP address of the Linux virtual machine. Returns null when VM creation is disabled."
  value       = module.linux_vm.private_ip_address
}

output "vm_public_ip_address" {
  description = "The public IP address of the Linux virtual machine. Returns null when public IP creation is disabled."
  value       = module.linux_vm.public_ip_address
}

output "vm_network_security_group_id" {
  description = "The NSG ID of the Linux virtual machine. Returns null when NSG creation is disabled."
  value       = module.linux_vm.network_security_group_id
}

output "vm_data_disk_ids" {
  description = "A map of VM data disk keys to managed disk IDs."
  value       = module.linux_vm.data_disk_ids
}
