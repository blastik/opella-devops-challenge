project     = "opella"
environment = "prod"
location    = "eastus"

vnet_address_space = ["10.1.0.0/16"]
subnet_app_prefix  = "10.1.1.0/24"
subnet_data_prefix = "10.1.2.0/24"

vm_size           = "Standard_D2s_v3" # x64 — standardBpsv2Family has 0 quota; DSv3 family has 10-core quota available
vm_admin_username = "azureuser"

tags = {
  CostCenter = "Engineering"
}
