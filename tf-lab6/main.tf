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
  name = var.rg_name
  location = var.location

}

resource "azurerm_recovery_services_vault" "recovault" {
  name = var.recovaultname
  resource_group_name = resource.azurerm_resource_group.RG.name
  location = var.location
  sku = "Standard"
  storage_mode_type = "LocallyRedundant"
  
}
