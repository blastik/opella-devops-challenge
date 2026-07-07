module "resource_group" {
  source = "./module/resource-group"

  name     = var.resource_group_name
  location = var.location
  tags     = local.tags
}

data "azurerm_client_config" "current" {}

module "network" {
  source = "./module/network"

  resource_group_name          = module.resource_group.name
  location                     = var.location
  vnet_name                    = var.vnet_name
  address_space                = var.address_space
  subnet_name                  = var.subnet_name
  subnet_address_prefixes      = var.subnet_address_prefixes
  nsg_name                     = var.nsg_name
  vm_name                      = var.vm_name
  vm_size                      = var.vm_size
  admin_username               = var.admin_username
  admin_password               = var.admin_password
  admin_ssh_public_key         = var.admin_ssh_public_key
  allowed_ssh_cidrs            = var.allowed_ssh_cidrs
  os_disk_caching              = var.vm_os_disk_caching
  os_disk_storage_account_type = var.vm_os_disk_storage_account_type
  source_image_publisher       = var.vm_source_image_publisher
  source_image_offer           = var.vm_source_image_offer
  source_image_sku             = var.vm_source_image_sku
  source_image_version         = var.vm_source_image_version
  tags                         = local.tags
}

module "storage" {
  source = "./module/storage-account"

  name                            = var.storage_account_name
  resource_group_name             = module.resource_group.name
  location                        = var.location
  account_tier                    = var.storage_account_tier
  account_replication_type        = var.storage_account_replication_type
  enable_blob_versioning          = var.storage_enable_blob_versioning
  blob_delete_retention_days      = var.storage_blob_delete_retention_days
  container_delete_retention_days = var.storage_container_delete_retention_days
  version_delete_after_days       = var.storage_version_delete_after_days
  public_network_access_enabled   = var.storage_public_network_access_enabled
  network_default_action          = var.storage_network_default_action
  tags                            = local.tags
}

resource "azurerm_service_plan" "this" {
  count                  = var.deploy_web_stack ? 1 : 0
  name                   = "plan-${var.environment}"
  resource_group_name    = module.resource_group.name
  location               = var.location
  os_type                = "Linux"
  sku_name               = var.app_service_plan_sku
  worker_count           = contains(["F1", "D1"], var.app_service_plan_sku) ? null : var.app_service_plan_worker_count
  zone_balancing_enabled = var.app_service_zone_balancing_enabled
  tags                   = local.tags
}

resource "azurerm_linux_web_app" "this" {
  count                         = var.deploy_web_stack ? 1 : 0
  name                          = "wp-${var.environment}-${random_string.app_suffix.result}"
  resource_group_name           = module.resource_group.name
  location                      = var.location
  service_plan_id               = azurerm_service_plan.this[0].id
  https_only                    = true
  client_affinity_enabled       = false
  public_network_access_enabled = true

  depends_on = [
    null_resource.wordpress_database,
    azurerm_mysql_flexible_server_firewall_rule.allow_azure_services,
  ]

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on           = true
    ftps_state          = "FtpsOnly"
    minimum_tls_version = "1.2"
    health_check_path   = "/"
    http2_enabled       = true
    application_stack {
      docker_image_name   = "wordpress:latest"
      docker_registry_url = "https://index.docker.io"
    }
  }

  app_settings = {
    WEBSITES_PORT                       = "80"
    WEBSITES_ENABLE_APP_SERVICE_STORAGE = "true"
    WORDPRESS_DB_HOST                   = "${azurerm_mysql_flexible_server.this.fqdn}:3306"
    WORDPRESS_DB_NAME                   = "wordpress"
    WORDPRESS_DB_USER                   = var.mysql_admin_username
    WORDPRESS_DB_PASSWORD               = var.mysql_admin_password
  }

  logs {
    application_logs {
      file_system_level = "Information"
    }
    http_logs {
      file_system {
        retention_in_days = 7
        retention_in_mb   = 35
      }
    }
  }

  tags = local.tags
}

resource "azurerm_mysql_flexible_server" "this" {
  name                         = "mysql-${var.environment}-${random_string.app_suffix.result}"
  resource_group_name          = module.resource_group.name
  location                     = var.location
  administrator_login          = var.mysql_admin_username
  administrator_password       = var.mysql_admin_password
  backup_retention_days        = 7
  geo_redundant_backup_enabled = true
  sku_name                     = var.mysql_sku_name
  version                      = "8.0.21"
  zone                         = "1"
  tags                         = local.tags
}

resource "azurerm_mysql_flexible_server_firewall_rule" "allow_azure_services" {
  name                = "allow-azure-services"
  resource_group_name = module.resource_group.name
  server_name         = azurerm_mysql_flexible_server.this.name
  start_ip_address    = "0.0.0.0"
  end_ip_address      = "0.0.0.0"
}

resource "null_resource" "wordpress_database" {
  triggers = {
    server_name = azurerm_mysql_flexible_server.this.name
    database    = "wordpress"
  }

  provisioner "local-exec" {
    command     = <<EOT
set -euo pipefail

if az mysql flexible-server db show \
  --resource-group "${module.resource_group.name}" \
  --server-name "${azurerm_mysql_flexible_server.this.name}" \
  --database-name "wordpress" >/dev/null 2>&1; then
  echo "WordPress database already exists."
else
  az mysql flexible-server db create \
    --resource-group "${module.resource_group.name}" \
    --server-name "${azurerm_mysql_flexible_server.this.name}" \
    --database-name "wordpress" \
    --charset "utf8" \
    --collation "utf8_unicode_ci"
fi
EOT
    interpreter = ["/bin/bash", "-c"]
  }
}

resource "azurerm_monitor_autoscale_setting" "this" {
  count               = var.deploy_web_stack ? 1 : 0
  name                = "autoscale-${var.environment}"
  resource_group_name = module.resource_group.name
  location            = var.location
  target_resource_id  = azurerm_service_plan.this[0].id

  profile {
    name = "default"

    capacity {
      default = 1
      minimum = 1
      maximum = 3
    }

    rule {
      metric_trigger {
        metric_name        = "CpuPercentage"
        metric_resource_id = azurerm_service_plan.this[0].id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "GreaterThan"
        threshold          = 70
      }

      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }

    rule {
      metric_trigger {
        metric_name        = "CpuPercentage"
        metric_resource_id = azurerm_service_plan.this[0].id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "LessThan"
        threshold          = 30
      }

      scale_action {
        direction = "Decrease"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }
  }
}

resource "azurerm_key_vault" "this" {
  name                          = substr(replace("${var.key_vault_name}${random_string.app_suffix.result}", "-", ""), 0, 24)
  location                      = var.location
  resource_group_name           = module.resource_group.name
  tenant_id                     = var.tenant_id
  sku_name                      = "standard"
  purge_protection_enabled      = true
  public_network_access_enabled = false
  soft_delete_retention_days    = 90
  enable_rbac_authorization     = var.key_vault_enable_rbac_authorization
  tags                          = local.tags
}

resource "azurerm_key_vault_access_policy" "deployer" {
  count        = var.key_vault_enable_rbac_authorization ? 0 : 1
  key_vault_id = azurerm_key_vault.this.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  secret_permissions = [
    "Get",
    "Set",
    "List",
    "Delete",
    "Recover",
    "Purge",
  ]
}

resource "azurerm_role_assignment" "key_vault_secrets_officer" {
  count                = var.key_vault_enable_rbac_authorization && var.key_vault_create_rbac_role_assignment ? 1 : 0
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_key_vault_secret" "mysql_admin_password" {
  count           = var.key_vault_manage_mysql_admin_secret ? 1 : 0
  name            = "mysql-admin-password"
  value           = var.mysql_admin_password
  key_vault_id    = azurerm_key_vault.this.id
  content_type    = "password"
  expiration_date = timeadd(timestamp(), "8760h")
  depends_on = [
    azurerm_key_vault.this,
    azurerm_key_vault_access_policy.deployer,
    azurerm_role_assignment.key_vault_secrets_officer,
  ]
}

resource "azurerm_private_endpoint" "mysql" {
  count               = var.enable_private_endpoint && var.private_endpoint_subnet_id != "" ? 1 : 0
  name                = "pe-mysql-${var.environment}"
  location            = var.location
  resource_group_name = module.resource_group.name
  subnet_id           = var.private_endpoint_subnet_id
  tags                = local.tags

  private_service_connection {
    name                           = "psc-mysql-${var.environment}"
    private_connection_resource_id = azurerm_mysql_flexible_server.this.id
    subresource_names              = ["mysqlServer"]
    is_manual_connection           = false
  }
}

resource "azurerm_monitor_diagnostic_setting" "webapp" {
  count              = var.deploy_web_stack ? 1 : 0
  name               = "diag-webapp-${var.environment}"
  target_resource_id = azurerm_linux_web_app.this[0].id
  storage_account_id = module.storage.id

  enabled_log {
    category = "AppServiceHTTPLogs"
  }

  enabled_log {
    category = "AppServiceConsoleLogs"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}

resource "azurerm_monitor_action_group" "this" {
  name                = "ag-${var.environment}"
  resource_group_name = module.resource_group.name
  short_name          = "ag-${var.environment}"

  email_receiver {
    name                    = "ops-email"
    email_address           = var.monitor_email_receiver
    use_common_alert_schema = true
  }

  tags = local.tags
}

resource "azurerm_monitor_metric_alert" "webapp_cpu" {
  count               = var.deploy_web_stack ? 1 : 0
  name                = "alert-webapp-cpu-${var.environment}"
  resource_group_name = module.resource_group.name
  scopes              = [azurerm_service_plan.this[0].id]
  description         = "Alert when App Service plan CPU is high"
  severity            = 3
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Web/serverfarms"
    metric_name      = "CpuPercentage"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }
}

resource "random_string" "app_suffix" {
  length  = 6
  upper   = false
  special = false
}
