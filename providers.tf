terraform {

  required_providers {

    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.33"
    }

  }

}

provider "azurerm" {

  features {}

}
