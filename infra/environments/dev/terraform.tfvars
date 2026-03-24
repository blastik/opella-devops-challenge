project     = "opella"
environment = "dev"
location    = "eastus"

vnet_address_space = ["10.0.0.0/16"]
subnet_app_prefix  = "10.0.1.0/24"
subnet_data_prefix = "10.0.2.0/24"

vm_size           = "Standard_B2pls_v2" # B1s/B2s capacity restricted in eastus at time of testing
vm_admin_username = "azureuser"

# alert_email = "ops@example.com"  # uncomment when observability resources are enabled

tags = {
  CostCenter = "Engineering"
}
