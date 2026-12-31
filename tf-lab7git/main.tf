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
  subscription_id = var.subscription-id
  }

resource "azurerm_resource_group" "RG" {
  location = "central india"
  name     = "newrg"

}

resource "azurerm_virtual_network" "vnet" {
  name                = "testvnet"
  resource_group_name = azurerm_resource_group.RG.name
  address_space       = ["10.10.10.0/24"]
  location            = "central india"
}
resource "azurerm_subnet" "snet" {
  resource_group_name  = azurerm_resource_group.RG.name
  address_prefixes     = ["10.10.10.0/28"]
  virtual_network_name = azurerm_virtual_network.vnet.name
  name                 = "testsubnet"
}

resource "azurerm_network_interface" "nic" {
  name                = "testnic"
  location            = "central india"
  resource_group_name = azurerm_resource_group.RG.name
  ip_configuration {
    name                          = "testprivip"
    subnet_id                     = azurerm_subnet.snet.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_recovery_services_vault" "reco" {
  name                = "testreco"
  location            = azurerm_resource_group.RG.location
  resource_group_name = azurerm_resource_group.RG.name
  sku                 = "Standard"
}

resource "azurerm_backup_policy_vm" "bkppolicy" {
  name                = "backuppolicy"
  resource_group_name = azurerm_resource_group.RG.name
  recovery_vault_name = azurerm_recovery_services_vault.reco.name

  timezone = "UTC"
  backup {
    frequency = "Daily"
    time      = "09:00"
  }
  retention_daily {
    count = 10
  }
  retention_weekly {
    count    = 2
    weekdays = ["Sunday", "Wednesday", "Friday", "Saturday"]
  }
  retention_monthly {
    count    = 3
    weekdays = ["Sunday"]
    weeks    = ["First"]
  }
  retention_yearly {
    count    = 1
    weekdays = ["Sunday"]
    weeks    = ["First"]
    months   = ["January"]
  }
}




resource "azurerm_linux_virtual_machine" "name" {
  name                            = var.machname
  location                        = "central india"
  resource_group_name             = azurerm_resource_group.RG.name
  size                            = "Standard_D2s_v6"
  disable_password_authentication = false
  admin_username                  = "superazure"
  #disk_controller_type = "NVMe"
  admin_password = "NGpassword@123"
  network_interface_ids = [azurerm_network_interface.nic.id]
  
  


  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "RedHat"
    offer     = "RHEL"
    sku       = "8-lvm-gen2"
    version   = "latest"
  }
  patch_assessment_mode = "ImageDefault"

  patch_mode = "ImageDefault"
   
}
