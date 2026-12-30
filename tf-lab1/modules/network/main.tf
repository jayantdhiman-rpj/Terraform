resource "azurerm_resource_group" "rg" {
name = "rg-${var.prefix}"
location = var.location
}

resource "azurerm_virtual_network" "vnet" {
name = "vnet-${var.prefix}"
address_space = var.address_space
location = azurerm_resource_group.rg.location
resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "subnet" {
for_each = var.subnets
name = "snet-${each.key}"
resource_group_name = azurerm_resource_group.rg.name
address_prefixes = [each.value]
virtual_network_name = azurerm_virtual_network.vnet.name
}
