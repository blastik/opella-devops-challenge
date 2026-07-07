resource_group_name  = "rg-tfstate"
storage_account_name = "sttfstategdpdev01"
container_name       = "tfstate"
key                  = "dev.terraform.tfstate"
use_azuread_auth     = true
use_oidc             = true