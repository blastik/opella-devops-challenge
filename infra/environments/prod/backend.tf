# -----------------------------------------------------------------------------
# Backend configuration is intentionally left empty here.
# The backend is selected at init time via -backend-config flag:
#
#   Local (default for this exercise):
#     terraform init
#
#   Remote (Azure Blob Storage — for team/CI use):
#     terraform init -backend-config=backend.azurerm.tfbackend
#
# See backend.azurerm.tfbackend.example for the remote configuration template.
# See DESIGN.md for the rationale behind this approach.
# -----------------------------------------------------------------------------
terraform {
  backend "local" {}
}
