# The input file for creating a virtual network in Azure using Terraform in PreProd environment.

required = {
  resource_group_name = "rg-preprod-vnet"
  vnet_name           = "preprod-vnet"
  location            = "eastus"
  address_space       = ["10.1.0.0/16"]
}

optional = {
  create_resource_group = false
  create_key_vault      = true
  dns_servers           = ["10.1.0.4"]
  subnets = {
    subnet1 = {
      name              = "preprod-subnet-1"
      address_prefixes  = ["10.1.1.0/24"]
      service_endpoints = ["Microsoft.Storage"]
    }
    subnet2 = {
      name             = "preprod-subnet-2"
      address_prefixes = ["10.1.2.0/24"]
    }
  }
  tags = {
    environment = "preprod"
    project     = "azure_vnet_module"
  }
  key_vault = {
    key_vault_name                  = "kv-preprod-opella-001"
    sku_name                        = "standard"
    enabled_for_deployment          = true
    enabled_for_disk_encryption     = true
    enabled_for_template_deployment = true
    purge_protection_enabled        = true
    soft_delete_retention_days      = 30
    network_rules = {
      bypass         = "AzureServices"
      default_action = "Allow"
    }
  }
}
