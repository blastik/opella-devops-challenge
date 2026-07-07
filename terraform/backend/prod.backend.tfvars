resource_group_name  = "rg-tfstate"
storage_account_name = "sttfstategdpprod01"
container_name       = "tfstate"
key                  = "prod.terraform.tfstate"
use_azuread_auth     = true
use_oidc             = true
