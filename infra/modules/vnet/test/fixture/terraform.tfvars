# Example default values for testing. These can be overridden by passing in a different .tfvars file when running terraform commands, or by setting environment variables with the TF_VAR_ prefix (e.g. TF_VAR_vnet_name="my-vnet").

vnet_name     = "terratest-vnet"
location      = "westeurope"
address_space = ["10.0.0.0/16"]

subnets = {
  "web-sn" = {
    address_prefix    = "10.0.1.0/24"
    service_endpoints = ["Microsoft.Storage"]
    nsg_rules = [
      {
        name                       = "allow-https"
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "443"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
      }
    ]
  }
  "app-sn" = {
    address_prefix = "10.0.2.0/24"
  }
}

tags = {
  project     = "terratest"
  environment = "dev"
  location    = "westeurope"
  owner       = "devops-team"
  managed_by  = "terraform"
  cost_center = "engineering"
}
