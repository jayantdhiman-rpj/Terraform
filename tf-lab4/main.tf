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

resource "azurerm_resource_group" "RG" {
  name     = var.RG_NAME
  location = var.location
  
}

resource "azurerm_network_security_group" "NSG" {
  name                = var.nsg_name
  location            = resource.azurerm_resource_group.RG.location
  resource_group_name = resource.azurerm_resource_group.RG.name
}

resource "azurerm_virtual_network" "VNET" {
  name                = var.vnet_name
  location            = resource.azurerm_resource_group.RG.location
  resource_group_name = resource.azurerm_resource_group.RG.name
  address_space       = ["10.0.0.0/16"]
  dns_servers         = ["10.0.0.4", "10.0.0.5"]

  subnet {
    name             = "subnet1"
    address_prefixes = ["10.0.1.0/24"]
  }

  subnet {
    name             = "subnet2"
    address_prefixes = ["10.0.2.0/24"]
    security_group   = azurerm_network_security_group.NSG.id
  }

  tags = {
    environment = "Production"
  }
}
