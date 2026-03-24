resource "azurerm_public_ip" "vm" {
  name                = "pip-vm-${local.prefix}-${var.location}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags
}

resource "azurerm_network_interface" "vm" {
  name                = "nic-vm-${local.prefix}-${var.location}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = module.vnet.subnet_ids["snet-app-${var.environment}"]
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm.id
  }

  tags = local.common_tags
}

resource "azurerm_linux_virtual_machine" "this" {
  name                  = "vm-${local.prefix}-${var.location}"
  resource_group_name   = azurerm_resource_group.this.name
  location              = azurerm_resource_group.this.location
  size                  = var.vm_size
  admin_username        = var.vm_admin_username
  network_interface_ids = [azurerm_network_interface.vm.id]

  admin_ssh_key {
    username   = var.vm_admin_username
    public_key = var.vm_ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  # ARM64 image to match B2pls_v2 ARM64 VM size
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-arm64"
    version   = "latest"
  }

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# Observability — omitted from this exercise to avoid cost on a personal account.
# In a production environment the following would be added:
#
#   - azurerm_log_analytics_workspace    — central log/metric sink
#   - azurerm_monitor_diagnostic_setting — VNet metrics forwarded to LAW
#   - azurerm_monitor_action_group       — email/PagerDuty alert routing
#   - azurerm_monitor_metric_alert       — VM CPU > 80% for 5 minutes
# -----------------------------------------------------------------------------
