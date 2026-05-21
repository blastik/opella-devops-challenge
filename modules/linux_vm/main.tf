# ---------------------------------------------------------------------------
# Linux Virtual Machine module — main
# ---------------------------------------------------------------------------

data "azurerm_key_vault_secret" "admin_ssh_public_key" {
  count = var.create_vm && var.admin_ssh_public_key == null && var.admin_ssh_public_key_secret != null ? 1 : 0

  name         = var.admin_ssh_public_key_secret.name
  key_vault_id = var.admin_ssh_public_key_secret.key_vault_id
}

locals {
  admin_ssh_public_key = var.admin_ssh_public_key != null ? var.admin_ssh_public_key : try(data.azurerm_key_vault_secret.admin_ssh_public_key[0].value, null)
}

resource "azurerm_public_ip" "pip" {
  count = var.create_vm && var.enable_public_ip ? 1 : 0

  name                = "${var.vm_name}-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = var.public_ip_allocation_method
  sku                 = var.public_ip_sku
  zones               = var.zone == null ? null : [var.zone]
  tags                = var.tags
}

resource "azurerm_network_security_group" "nsg" {
  count = var.create_vm && var.enable_network_security_group ? 1 : 0

  name                = "${var.vm_name}-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_network_security_rule" "rules" {
  for_each = var.create_vm && var.enable_network_security_group ? {
    for rule in var.security_rules : rule.name => rule
  } : {}

  name                                       = each.value.name
  priority                                   = each.value.priority
  direction                                  = each.value.direction
  access                                     = each.value.access
  protocol                                   = each.value.protocol
  source_port_range                          = each.value.source_port_range
  source_port_ranges                         = each.value.source_port_ranges
  destination_port_range                     = each.value.destination_port_range
  destination_port_ranges                    = each.value.destination_port_ranges
  source_address_prefix                      = each.value.source_address_prefix
  source_address_prefixes                    = each.value.source_address_prefixes
  destination_address_prefix                 = each.value.destination_address_prefix
  destination_address_prefixes               = each.value.destination_address_prefixes
  source_application_security_group_ids      = each.value.source_application_security_group_ids
  destination_application_security_group_ids = each.value.destination_application_security_group_ids
  description                                = each.value.description
  resource_group_name                        = var.resource_group_name
  network_security_group_name                = azurerm_network_security_group.nsg[0].name
}

resource "azurerm_network_interface" "nic" {
  count = var.create_vm ? 1 : 0

  name                           = "${var.vm_name}-nic"
  location                       = var.location
  resource_group_name            = var.resource_group_name
  accelerated_networking_enabled = var.accelerated_networking_enabled
  ip_forwarding_enabled          = var.ip_forwarding_enabled

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = var.private_ip_address_allocation
    private_ip_address            = var.private_ip_address_allocation == "Static" ? var.private_ip_address : null
    public_ip_address_id          = var.enable_public_ip ? azurerm_public_ip.pip[0].id : null
  }

  tags = var.tags
}

resource "azurerm_network_interface_security_group_association" "nic_nsg" {
  count = var.create_vm && var.enable_network_security_group ? 1 : 0

  network_interface_id      = azurerm_network_interface.nic[0].id
  network_security_group_id = azurerm_network_security_group.nsg[0].id
}

resource "azurerm_linux_virtual_machine" "vm" {
  count = var.create_vm ? 1 : 0

  name                            = var.vm_name
  computer_name                   = var.computer_name
  resource_group_name             = var.resource_group_name
  location                        = var.location
  size                            = var.vm_size
  zone                            = var.zone
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.nic[0].id]
  custom_data                     = var.custom_data == null ? null : base64encode(var.custom_data)
  encryption_at_host_enabled      = var.encryption_at_host_enabled

  admin_ssh_key {
    username   = var.admin_username
    public_key = local.admin_ssh_public_key
  }

  dynamic "identity" {
    for_each = var.identity == null ? [] : [var.identity]
    content {
      type         = identity.value.type
      identity_ids = length(identity.value.identity_ids) == 0 ? null : identity.value.identity_ids
    }
  }

  os_disk {
    caching              = var.os_disk.caching
    storage_account_type = var.os_disk.storage_account_type
    disk_size_gb         = var.os_disk.disk_size_gb
  }

  source_image_reference {
    publisher = var.source_image_reference.publisher
    offer     = var.source_image_reference.offer
    sku       = var.source_image_reference.sku
    version   = var.source_image_reference.version
  }

  boot_diagnostics {
    storage_account_uri = var.boot_diagnostics_storage_account_uri
  }

  tags = var.tags

  lifecycle {
    precondition {
      condition     = local.admin_ssh_public_key != null && can(regex("^(ssh-rsa|ssh-ed25519) ", local.admin_ssh_public_key))
      error_message = "Provide admin_ssh_public_key or admin_ssh_public_key_secret with a valid SSH public key."
    }
  }
}

resource "azurerm_managed_disk" "data_disks" {
  for_each = var.create_vm ? var.data_disks : {}

  name                 = "${var.vm_name}-${each.key}"
  location             = var.location
  resource_group_name  = var.resource_group_name
  storage_account_type = each.value.storage_account_type
  create_option        = "Empty"
  disk_size_gb         = each.value.disk_size_gb
  zone                 = var.zone
  tags                 = var.tags
}

resource "azurerm_virtual_machine_data_disk_attachment" "data_disks" {
  for_each = var.create_vm ? var.data_disks : {}

  managed_disk_id    = azurerm_managed_disk.data_disks[each.key].id
  virtual_machine_id = azurerm_linux_virtual_machine.vm[0].id
  lun                = each.value.lun
  caching            = each.value.caching
  create_option      = each.value.create_option
}
