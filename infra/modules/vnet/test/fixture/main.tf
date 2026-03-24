# -----------------------------------------------------------------------------
# Test fixture for the vnet module.
# Not intended for production use — exists solely to support Terratest runs.
# -----------------------------------------------------------------------------

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }

  backend "local" {}
}

# Authentication uses Azure CLI credentials (az login).
# ARM_SUBSCRIPTION_ID and ARM_TENANT_ID must be set — see .env.example.
# No service principal required for local development.
provider "azurerm" {
  features {}
  use_cli = true
}

resource "azurerm_resource_group" "test" {
  name     = "terratest-${random_id.rgid.hex}-rg"
  location = var.location
}

resource "random_id" "rgid" {
  byte_length = 4
}

module "vnet" {
  source        = "../../"
  rg_name       = azurerm_resource_group.test.name
  vnet_name     = var.vnet_name
  location      = var.location
  address_space = var.address_space
  subnets       = var.subnets
  tags          = var.tags
}
