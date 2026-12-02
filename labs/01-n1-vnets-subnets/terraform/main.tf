locals {
  tags = {
    Owner      = var.owner
    Purpose    = "lab"
    Lab        = "n1"
    AutoDelete = "true"
  }

  # Flatten vnets -> subnets into one map keyed by "vnet/subnet".
  subnets = merge([
    for vnet_name, v in var.vnets : {
      for subnet_name, prefix in v.subnets :
      "${vnet_name}/${subnet_name}" => {
        vnet   = vnet_name
        name   = subnet_name
        prefix = prefix
      }
    }
  ]...)
}

resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.tags
}

resource "azurerm_virtual_network" "vnet" {
  for_each            = var.vnets
  name                = each.key
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  address_space       = each.value.address_space
  tags                = local.tags
}

resource "azurerm_subnet" "subnet" {
  for_each             = local.subnets
  name                 = each.value.name
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.vnet[each.value.vnet].name
  address_prefixes     = [each.value.prefix]
}

resource "azurerm_public_ip" "lab" {
  name                = "pip-lab-n1"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  allocation_method   = "Static"
  sku                 = "Standard"
  ip_version          = "IPv4"
  tags                = local.tags
}
