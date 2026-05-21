# The input file for creating a virtual network in Azure using Terraform in Prod environment.

required = {
  resource_group_name = "rg-prod-vnet"
  vnet_name           = "prod-vnet"
  location            = "eastus"
  address_space       = ["10.2.0.0/16"]
}

optional = {
  create_resource_group = false
  create_key_vault      = true
  dns_servers           = ["10.2.0.4"]
  subnets = {
    subnet1 = {
      name              = "prod-subnet-1"
      address_prefixes  = ["10.2.1.0/24"]
      service_endpoints = ["Microsoft.Storage"]
    }
    subnet2 = {
      name             = "prod-subnet-2"
      address_prefixes = ["10.2.2.0/24"]
    }
  }
  tags = {
    environment = "prod"
    project     = "azure_vnet_module"
  }
  key_vault = {
    key_vault_name                  = "kv-prod-opella-001"
    sku_name                        = "premium"
    enabled_for_deployment          = true
    enabled_for_disk_encryption     = true
    enabled_for_template_deployment = true
    purge_protection_enabled        = true
    soft_delete_retention_days      = 90
    network_rules = {
      bypass         = "AzureServices"
      default_action = "Allow"
    }
  }
}
