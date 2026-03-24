terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
  skip_provider_registration = true # Used on Azure Free Tier to avoid provider registration errors
}

locals {
  prefix = "${var.project}-${var.environment}"

  common_tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Project     = var.project
  })
}

resource "azurerm_resource_group" "this" {
  name     = "${local.prefix}-${var.location}-rg"
  location = var.location
  tags     = local.common_tags
}
