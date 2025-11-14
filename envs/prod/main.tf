locals {
  base_tags = {
    environment = var.env
    app         = var.app
    region      = var.region
    owner       = "devops-team"
  }
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-${var.app}-${var.env}-${var.region}"
  location = var.region
  tags     = local.base_tags
}

module "vnet" {
  source              = "../../modules/vnet"
  name                = "vnet-${var.app}-${var.env}-${var.region}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.region

  address_space = var.vnet_address_space
  subnets       = var.subnets
  tags          = local.base_tags
}

module "nsg" {
  source              = "../../modules/nsg"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.region
  nsgs                = var.nsgs
  tags                = local.base_tags
}

resource "azurerm_subnet_network_security_group_association" "vm" {
  subnet_id                 = module.vnet.subnet_ids["subnet-vm"]
  network_security_group_id = module.nsg.nsg_ids["vm"]
}

module "vm" {
  source              = "../../modules/vm"
  name                = "vm-${var.app}-${var.env}-01"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.region
  subnet_id           = module.vnet.subnet_ids["subnet-vm"]
  admin_username      = var.admin_username
  ssh_public_key      = file(var.ssh_public_key_path)
  vm_size             = "Standard_B2s"
  tags                = local.base_tags
}

