terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-${var.prefix}-lab1"
  location = var.location
}

resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-${var.prefix}"
  address_space       = ["10.10.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}


resource "azurerm_subnet" "subnet" {
  name                 = "subnet-${var.prefix}"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes       = ["10.10.1.0/24"]
}

module "dev_network" {
 source = "./modules/network"
 prefix = "dev"
 location = "centralindia"
 address_space = ["10.1.0.0/16"]
 subnets = { web = "10.2.1.0/24", app = "10.1.2.0/24" }
}

module "test_network" {
 source = "./modules/network"
 prefix = "test"
 location = "centralindia"
 address_space = [ "10.2.0.0/16" ]
 subnets = { web = "10.2.1.0/24" }
}

output "dev_vnet_id" {
 value = module.dev_network.vnet_id
}
    