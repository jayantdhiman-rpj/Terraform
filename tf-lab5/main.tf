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

data "azurerm_resource_group" "RG" {
    name = var.rg_name
    
}

resource "azurerm_virtual_network" "vnet" {
    name = var.vnetname
  address_space = ["10.10.10.0/24"]
  location = data.azurerm_resource_group.RG.location
  resource_group_name = data.azurerm_resource_group.RG.name
    
}

resource "azurerm_subnet" "snet" {
  name = var.snetname
  address_prefixes = ["10.10.10.0/28"]
  virtual_network_name = resource.azurerm_virtual_network.vnet.name
  resource_group_name = data.azurerm_resource_group.RG.name
}
resource "azurerm_storage_account" "sgt_accnt" {
  name = var.sgt_accnt_name
  resource_group_name = data.azurerm_resource_group.RG.name
  location = data.azurerm_resource_group.RG.location
  account_replication_type = "LRS"
  account_tier = "Standard"

}