module "vnet" {
  source = "../../modules/vnet"

  rg_name       = azurerm_resource_group.this.name
  location      = azurerm_resource_group.this.location
  vnet_name     = "vnet-${local.prefix}-${var.location}"
  address_space = var.vnet_address_space

  subnets = {
    "snet-app-${var.environment}" = {
      address_prefix    = var.subnet_app_prefix
      service_endpoints = ["Microsoft.Storage"]
      nsg_rules = [
        {
          name                       = "allow-ssh"
          priority                   = 100
          direction                  = "Inbound"
          access                     = "Allow"
          protocol                   = "Tcp"
          source_port_range          = "*"
          destination_port_range     = "22"
          source_address_prefix      = "VirtualNetwork"
          destination_address_prefix = "*"
        },
        {
          name                       = "allow-http"
          priority                   = 110
          direction                  = "Inbound"
          access                     = "Allow"
          protocol                   = "Tcp"
          source_port_range          = "*"
          destination_port_range     = "80"
          source_address_prefix      = "Internet"
          destination_address_prefix = "*"
        }
      ]
    }
    "snet-data-${var.environment}" = {
      address_prefix    = var.subnet_data_prefix
      service_endpoints = ["Microsoft.Storage", "Microsoft.Sql"]
      nsg_rules = [
        {
          name                       = "deny-internet-inbound"
          priority                   = 100
          direction                  = "Inbound"
          access                     = "Deny"
          protocol                   = "*"
          source_port_range          = "*"
          destination_port_range     = "*"
          source_address_prefix      = "Internet"
          destination_address_prefix = "*"
        }
      ]
    }
  }

  tags = local.common_tags
}
