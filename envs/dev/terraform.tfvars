env    = "dev"
region = "eastus"
app    = "opella-demo"

vnet_address_space = ["10.10.0.0/16"]

subnets = {
  subnet-vm = {
    address_prefixes = ["10.10.1.0/24"]
  }
  subnet-app = {
    address_prefixes = ["10.10.2.0/24"]
  }
}

nsgs = {
  vm = {
    name = "nsg-opella-demo-dev-vm"
    security_rules = [
      {
        name                       = "allow-ssh"
        priority                   = 1000
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "22"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
      }
    ]
  }
}

admin_username = "opellaadmin"
admin_password = "OpellaAdmin123!"
