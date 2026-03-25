# Remote state via Azure Blob Storage.
# Backend values are passed at init time via -backend-config flags in CI,
# or via backend.azurerm.tfbackend for local use.
#
# The state storage account is provisioned separately:
# https://github.com/ictari/opella-tfstate
terraform {
  backend "azurerm" {}
}
