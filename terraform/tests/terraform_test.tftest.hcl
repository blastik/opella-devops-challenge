mock_provider "azurerm" {
  override_resource {
    target = module.resource_group.azurerm_resource_group.this
    values = {
      id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test"
      name = "rg-test"
    }
  }

  override_resource {
    target = module.network.azurerm_virtual_network.this
    values = {
      id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/vnet-test"
      name = "vnet-test"
    }
  }

  override_resource {
    target = module.network.azurerm_subnet.this
    values = {
      id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/vnet-test/subnets/snet-test"
      name = "snet-test"
    }
  }

  override_resource {
    target = module.network.azurerm_network_security_group.this
    values = {
      id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/networkSecurityGroups/nsg-test"
      name = "nsg-test"
    }
  }

  override_resource {
    target = module.network.azurerm_public_ip.this
    values = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/publicIPAddresses/vm-test-pip"
    }
  }

  override_resource {
    target = module.network.azurerm_network_interface.this
    values = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/networkInterfaces/vm-test-nic"
    }
  }

  override_resource {
    target = module.network.azurerm_linux_virtual_machine.this
    values = {
      id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Compute/virtualMachines/vm-test"
      name = "vm-test"
    }
  }

  override_resource {
    target = module.storage.azurerm_storage_account.this
    values = {
      id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Storage/storageAccounts/sttestacct001"
      name = "sttestacct001"
    }
  }

  override_resource {
    target = azurerm_service_plan.this[0]
    values = {
      id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Web/serverFarms/plan-test"
      name = "plan-test"
    }
  }

  override_resource {
    target = azurerm_linux_web_app.this[0]
    values = {
      id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Web/sites/wp-test"
      name = "wp-test"
    }
  }

  override_resource {
    target = azurerm_mysql_flexible_server.this
    values = {
      id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.DBforMySQL/flexibleServers/mysql-test"
      name = "mysql-test"
    }
  }

  override_resource {
    target = azurerm_key_vault.this
    values = {
      id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.KeyVault/vaults/kv-test"
      name = "kv-test"
    }
  }

  override_resource {
    target = azurerm_monitor_action_group.this
    values = {
      id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Insights/actionGroups/ag-test"
      name = "ag-test"
    }
  }
}

run "validate_network_module" {
  command = apply

  variables {
    environment          = "dev"
    tenant_id            = "00000000-0000-0000-0000-000000000000"
    location             = "eastus"
    resource_group_name  = "rg-test"
    vnet_name            = "vnet-test"
    subnet_name          = "snet-test"
    nsg_name             = "nsg-test"
    vm_name              = "vm-test"
    storage_account_name = "sttestacct001"
    admin_password       = "TestPassword123!"
    mysql_admin_password = "TestMySQLPassword123!"
    mysql_sku_name       = "B_Standard_B1ms"
  }

  assert {
    condition     = length(module.network.vnet_id) > 0
    error_message = "Expected the network module to produce a VNet ID."
  }

  assert {
    condition     = length(module.storage.name) > 0
    error_message = "Expected the storage module to produce a storage account name."
  }

  assert {
    condition     = length(azurerm_linux_web_app.this[0].name) > 0
    error_message = "Expected the root module to create a web app resource."
  }

  assert {
    condition     = length(azurerm_mysql_flexible_server.this.name) > 0
    error_message = "Expected the root module to create a MySQL flexible server resource."
  }

  assert {
    condition     = length(azurerm_key_vault.this.id) > 0
    error_message = "Expected the root module to create a Key Vault resource."
  }
}
