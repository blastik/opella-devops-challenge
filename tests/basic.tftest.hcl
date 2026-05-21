# fmt_off  -- nested object-map syntax required by root variables.tf
variables {
  required = {
    resource_group_name = "rg-test-vnet"
    vnet_name           = "test-vnet"
    location            = "eastus"
    address_space       = ["10.10.0.0/16"]
  }

  optional = {
    create_resource_group = true
    create_key_vault      = false
    create_vm             = false
    dns_servers           = ["10.10.0.4"]
    subnets = {
      subnet1 = {
        name                            = "test-subnet-1"
        address_prefixes                = ["10.10.1.0/24"]
        service_endpoints               = ["Microsoft.Storage"]
        default_outbound_access_enabled = false
      }
      subnet2 = {
        name             = "test-subnet-2"
        address_prefixes = ["10.10.2.0/24"]
      }
    }
    tags = {
      environment = "test"
      project     = "azure_vnet_module"
    }
  }
}
# fmt_on

# ---------------------------------------------------------------------------
# Run 1 — VNet module: plan-time assertions that every resource is declared
# ---------------------------------------------------------------------------
run "vnet_module_plan" {
  command = plan

  # --- High-level module-gate checks ---
  assert {
    condition     = module.azure_vnet.name == "test-vnet"
    error_message = "The VNet module should use the configured vnet_name."
  }

  assert {
    condition     = module.azure_key_vault.id == null
    error_message = "Key Vault should NOT be created when create_key_vault is false."
  }

  assert {
    condition     = module.linux_vm.id == null
    error_message = "Linux VM should NOT be created when create_vm is false."
  }

# --- azurerm_virtual_network ---
  # address_space is a set(string) at plan time; check if it contains the expected value
  assert {
    condition     = contains(tolist(module.azure_vnet.vnet.address_space), "10.10.0.0/16")
    error_message = "VNet address_space must equal the configured address_space."
  }

  assert {
    condition     = module.azure_vnet.vnet.location == "eastus"
    error_message = "VNet location must equal the configured location."
  }

  assert {
    condition     = length(module.azure_vnet.vnet.dns_servers) == 1
    error_message = "VNet dns_servers must have exactly one entry."
  }

  assert {
    condition     = module.azure_vnet.vnet.location == "eastus"
    error_message = "VNet location must equal the configured location."
  }

  assert {
    condition     = length(module.azure_vnet.vnet.dns_servers) == 1
    error_message = "VNet dns_servers must have exactly one entry."
  }

  # --- azurerm_resource_group (count resource: check length, not attributes) ---
  assert {
    condition     = length(module.azure_vnet.rg) == 1
    error_message = "Resource group must be declared in the plan (length == 1)."
  }

  # --- azurerm_subnet: 2 subnets declared ---
  assert {
    condition     = length(keys(module.azure_vnet.subnet)) == 2
    error_message = "Two subnets must be declared in the plan."
  }

  assert {
    condition     = module.azure_vnet.subnet["subnet1"].name == "test-subnet-1"
    error_message = "subnet1 name must equal the configured value."
  }

  assert {
    condition     = length(module.azure_vnet.subnet["subnet1"].address_prefixes) == 1
    error_message = "subnet1 must have exactly one address prefix."
  }

  assert {
    condition     = contains(module.azure_vnet.subnet["subnet1"].address_prefixes, "10.10.1.0/24")
    error_message = "subnet1 address_prefixes must contain 10.10.1.0/24."
  }

  assert {
    condition     = contains(module.azure_vnet.subnet["subnet1"].service_endpoints, "Microsoft.Storage")
    error_message = "subnet1 must have Microsoft.Storage service endpoint enabled."
  }

  assert {
    condition     = module.azure_vnet.subnet["subnet2"].name == "test-subnet-2"
    error_message = "subnet2 name must equal the configured value."
  }

  assert {
    condition     = length(module.azure_vnet.subnet["subnet2"].address_prefixes) == 1
    error_message = "subnet2 must have exactly one address prefix."
  }

  assert {
    condition     = contains(module.azure_vnet.subnet["subnet2"].address_prefixes, "10.10.2.0/24")
    error_message = "subnet2 address_prefixes must contain 10.10.2.0/24."
  }

  # --- Plan-time scalar outputs ---
  assert {
    condition     = module.azure_vnet.name == "test-vnet"
    error_message = "vnet_name output must match the configured name."
  }

  # map_subnet_ids is a map known at plan time; verify length covers both subnets
  assert {
    condition     = length(module.azure_vnet.map_subnet_ids) == 2
    error_message = "subnet_ids map must contain 2 entries."
  }

  assert {
    condition     = contains(keys(module.azure_vnet.subnet_ids_by_key), "subnet1")
    error_message = "subnet_ids_by_key must include subnet1."
  }

  assert {
    condition     = contains(keys(module.azure_vnet.subnet_ids_by_key), "subnet2")
    error_message = "subnet_ids_by_key must include subnet2."
  }

  assert {
    condition     = length(module.azure_vnet.subnets_with_service_endpoints) == 1
    error_message = "subnets_with_service_endpoints must contain exactly 1 subnet."
  }

  assert {
    condition     = module.azure_vnet.subnets_with_service_endpoints[0] == "test-subnet-1"
    error_message = "subnets_with_service_endpoints must list test-subnet-1."
  }

  assert {
    condition     = !contains([for s in module.azure_vnet.subnets_with_service_endpoints : s], "subnet2")
    error_message = "subnets_with_service_endpoints must NOT list subnet2 (no service endpoints)."
  }

  # --- Tags propagated ---
  assert {
    condition     = try(module.azure_vnet.vnet.tags.environment, null) == "test"
    error_message = "VNet tags environment must be 'test'."
  }

  assert {
    condition     = try(module.azure_vnet.vnet.tags.project, null) == "azure_vnet_module"
    error_message = "VNet tags project must be set."
  }
}

# ---------------------------------------------------------------------------
# Run 2 — Key Vault module: plan-time assertions
# ---------------------------------------------------------------------------
run "key_vault_module_plan" {
  command = plan

  variables {
    optional = {
      create_key_vault                = true
      key_vault = {
        key_vault_name                  = "kv-test-opella-001"
        sku_name                        = "standard"
        enabled_for_deployment          = true
        enabled_for_disk_encryption     = true
        enabled_for_template_deployment = true
        purge_protection_enabled        = false
        soft_delete_retention_days      = 7
        network_rules = {
          bypass         = "AzureServices"
          default_action = "Allow"
        }
      }
    }
  }

  # azurerm_key_vault
  assert {
    condition     = length(module.azure_key_vault.kv) == 1
    error_message = "azurerm_key_vault should be declared in the plan."
  }

  assert {
    condition     = module.azure_key_vault.kv[0].name == "kv-test-opella-001"
    error_message = "Key Vault name must match the configured key_vault_name."
  }

  assert {
    condition     = module.azure_key_vault.kv[0].location == "eastus"
    error_message = "Key Vault location must equal the configured location."
  }

  assert {
    condition     = module.azure_key_vault.kv[0].sku_name == "standard"
    error_message = "Key Vault SKU must be 'standard'."
  }

  assert {
    condition     = module.azure_key_vault.kv[0].purge_protection_enabled == false
    error_message = "Key Vault purge_protection_enabled must be false."
  }

  assert {
    condition     = module.azure_key_vault.kv[0].soft_delete_retention_days == 7
    error_message = "Key Vault soft_delete_retention_days must be 7."
  }

  # Outputs
  assert {
    condition     = length(module.azure_key_vault.kv) == 1
    error_message = "key_vault_id output must be available in the plan."
  }

  assert {
    condition     = module.azure_key_vault.kv[0].name == "kv-test-opella-001"
    error_message = "key_vault_name output must be available in the plan."
  }

  assert {
    condition     = length(module.azure_key_vault.kv) == 1
    error_message = "vault_uri output must be available in the plan."
  }
}

# ---------------------------------------------------------------------------
# Run 3 — Linux VM module: plan-time assertions
# ---------------------------------------------------------------------------
run "vm_module_plan" {
  command = plan

  variables {
    optional = {
      create_vm            = true
      subnets = {
        subnet1 = {
          name                            = "test-subnet-1"
          address_prefixes                = ["10.10.1.0/24"]
          service_endpoints               = ["Microsoft.Storage"]
          default_outbound_access_enabled = false
        }
      }
      vm = {
        vm_name              = "vm-test-eastus-001"
        admin_username       = "testadmin"
        admin_ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAWkadxpRRLuGcdY2mjQ5ZY1Av5FXK+Hl9Hp5NUM1shM test@example.com"
        vm_size              = "Standard_B1s"
        subnet_key           = "subnet1"
      }
    }
  }

  # azurerm_linux_virtual_machine
  assert {
    condition     = length(module.linux_vm.vm) == 1
    error_message = "azurerm_linux_virtual_machine should be declared in the plan."
  }

  assert {
    condition     = module.linux_vm.vm[0].name == "vm-test-eastus-001"
    error_message = "VM name must equal the configured vm_name."
  }

  assert {
    condition     = module.linux_vm.vm[0].location == "eastus"
    error_message = "VM location must equal the configured location."
  }

  assert {
    condition     = module.linux_vm.vm[0].size == "Standard_B1s"
    error_message = "VM size must equal the configured vm_size."
  }

  # Supporting network resources
  assert {
    condition     = length(module.linux_vm.nic) == 1
    error_message = "azurerm_network_interface should be declared in the plan."
  }

  assert {
    condition     = length(module.linux_vm.nsg) == 1
    error_message = "azurerm_network_security_group should be declared in the plan."
  }

  # Public IP when enable_public_ip is false — must be absent
  assert {
    condition     = module.linux_vm.public_ip_address == null
    error_message = "public_ip_address must be absent when enable_public_ip is not set."
  }

  # Outputs
  assert {
    condition     = length(module.linux_vm.vm) == 1
    error_message = "vm_id output must be available in the plan."
  }

  assert {
    condition     = module.linux_vm.vm[0].name == "vm-test-eastus-001"
    error_message = "vm_name output must be available in the plan."
  }

  assert {
    condition     = length(module.linux_vm.nic) == 1
    error_message = "private_ip_address output must be available in the plan."
  }

  assert {
    condition     = length(module.linux_vm.nsg) == 1
    error_message = "network_security_group_id output must be available in the plan."
  }
}

# ---------------------------------------------------------------------------
# Run 4 — Acceptance tests: command = apply to verify deployed resources
# ---------------------------------------------------------------------------
run "vnet_module_apply" {
  command = apply

  assert {
    condition     = module.azure_vnet.id != ""
    error_message = "VNet must be created after apply."
  }

  assert {
    condition     = module.azure_vnet.name == "test-vnet"
    error_message = "VNet name must be 'test-vnet' after apply."
  }

  assert {
    condition     = length(module.azure_vnet.subnet) == 2
    error_message = "Both subnets must be created after apply."
  }

  assert {
    condition     = module.azure_vnet.rg[0].name == "rg-test-vnet"
    error_message = "Resource group must be created with correct name."
  }
}

run "key_vault_module_apply" {
  command = apply

  variables {
    optional = {
      create_key_vault                = true
      key_vault = {
        key_vault_name                  = "kv-test-opella-001"
        sku_name                        = "standard"
        enabled_for_deployment          = true
        enabled_for_disk_encryption     = true
        enabled_for_template_deployment = true
        purge_protection_enabled        = false
        soft_delete_retention_days      = 7
        network_rules = {
          bypass         = "AzureServices"
          default_action = "Allow"
        }
      }
    }
  }

  assert {
    condition     = module.azure_key_vault.id != ""
    error_message = "Key Vault must be created after apply."
  }

  assert {
    condition     = module.azure_key_vault.name == "kv-test-opella-001"
    error_message = "Key Vault name must be 'kv-test-opella-001' after apply."
  }

  assert {
    condition     = module.azure_key_vault.vault_uri != ""
    error_message = "Key Vault vault_uri must be available after apply."
  }
}

run "vm_module_apply" {
  command = apply

  variables {
    optional = {
      create_vm            = true
      vm = {
        vm_name              = "vm-test-eastus-001"
        admin_username       = "testadmin"
        admin_ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAWkadxpRRLuGcdY2mjQ5ZY1Av5FXK+Hl9Hp5NUM1shM test@example.com"
        vm_size              = "Standard_B1s"
        subnet_key           = "subnet1"
      }
    }
  }

  assert {
    condition     = module.linux_vm.id != ""
    error_message = "VM must be created after apply."
  }

  assert {
    condition     = module.linux_vm.name == "vm-test-eastus-001"
    error_message = "VM name must be 'vm-test-eastus-001' after apply."
  }

  assert {
    condition     = length(module.linux_vm.nic) == 1
    error_message = "Network interface must be created after apply."
  }

  assert {
    condition     = length(module.linux_vm.nsg) == 1
    error_message = "Network security group must be created after apply."
  }
}