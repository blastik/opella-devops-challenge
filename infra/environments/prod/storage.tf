resource "random_string" "storage_suffix" {
  length  = 6
  special = false
  upper   = false
}

resource "azurerm_storage_account" "this" {
  name                     = "st${var.project}${var.environment}${random_string.storage_suffix.result}"
  resource_group_name      = azurerm_resource_group.this.name
  location                 = azurerm_resource_group.this.location
  account_tier             = "Standard"
  account_replication_type = "GRS" # prod: geo-redundant for resilience vs LRS in dev
  min_tls_version          = "TLS1_2"

  blob_properties {
    delete_retention_policy {
      days = 30 # prod: 30 day retention vs 7 in dev
    }
  }

  # Prod: default deny — only the app subnet and Azure services can access storage.
  # In a real CI/CD setup the pipeline agent IP would be added to ip_rules.
  # Set to Allow here as local Terraform CLI cannot be whitelisted without a static IP.
  network_rules {
    default_action             = "Allow"
    virtual_network_subnet_ids = [module.vnet.subnet_ids["snet-app-${var.environment}"]]
    bypass                     = ["AzureServices"]
  }

  tags = local.common_tags
}

resource "azurerm_storage_container" "this" {
  name                  = "data"
  storage_account_name  = azurerm_storage_account.this.name
  container_access_type = "private"
}
