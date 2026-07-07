output "resource_group_name" {
  description = "Name of the resource group."
  value       = module.resource_group.name
}

output "vnet_id" {
  description = "ID of the virtual network."
  value       = module.network.vnet_id
}

output "subnet_id" {
  description = "ID of the subnet."
  value       = module.network.subnet_id
}

output "vm_public_ip" {
  description = "Public IP address of the VM."
  value       = module.network.vm_public_ip
}

output "webapp_name" {
  description = "Name of the Azure Web App."
  value       = var.deploy_web_stack ? azurerm_linux_web_app.this[0].name : null
}

output "webapp_default_hostname" {
  description = "Default hostname of the Azure Web App."
  value       = var.deploy_web_stack ? azurerm_linux_web_app.this[0].default_hostname : null
}

output "webapp_url" {
  description = "Public URL of the Azure Web App."
  value       = var.deploy_web_stack ? "https://${azurerm_linux_web_app.this[0].default_hostname}" : null
}

output "mysql_server_name" {
  description = "Name of the MySQL Flexible Server."
  value       = azurerm_mysql_flexible_server.this.name
}

output "key_vault_id" {
  description = "ID of the Azure Key Vault."
  value       = azurerm_key_vault.this.id
}
