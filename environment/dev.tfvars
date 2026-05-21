# The input file for creating a virtual network in Azure using Terraform in Dev environment.

required = {
  resource_group_name = "rg-dev-vnet"
  vnet_name           = "dev-vnet"
  location            = "eastus"
  address_space       = ["10.0.0.0/16"]
}

optional = {
  create_resource_group = true
  create_key_vault      = true
  create_vm             = true
  dns_servers           = ["10.0.0.4"]
  subnets = {
    subnet1 = {
      name              = "dev-subnet-1"
      address_prefixes  = ["10.0.1.0/24"]
      service_endpoints = ["Microsoft.Storage"]
    }
    subnet2 = {
      name             = "dev-subnet-2"
      address_prefixes = ["10.0.2.0/24"]
    }
  }
  tags = {
    environment = "dev"
    project     = "azure_vnet_module"
  }
  key_vault = {
    key_vault_name                  = "kv-dev-opella-001"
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
  vm = {
    vm_name              = "vm-dev-eastus-001"
    subnet_key           = "subnet1"
    admin_username       = "azureuser"
    admin_ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAWkadxpRRLuGcdY2mjQ5ZY1Av5FXK+Hl9Hp5NUM1shM dev@example.com"
    vm_size              = "Standard_B1s"
  }
}
