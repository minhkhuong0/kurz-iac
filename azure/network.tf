resource "azurerm_virtual_network" "kurz" {
  name                = "kurz-vn"
  location            = azurerm_resource_group.kurz.location
  resource_group_name = azurerm_resource_group.kurz.name
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "kurz-db" {
  name                 = "kurz-db-sn"
  resource_group_name  = azurerm_resource_group.kurz.name
  virtual_network_name = azurerm_virtual_network.kurz.name
  address_prefixes     = ["10.0.2.0/24"]
  service_endpoint {
    service = "Microsoft.Storage"
  }
  delegation {
    name = "fs"
    service_delegation {
      name = "Microsoft.DBforPostgreSQL/flexibleServers"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
      ]
    }
  }
}

resource "azurerm_subnet" "kurz-app" {
  name                 = "kurz-app-sn"
  resource_group_name  = azurerm_resource_group.kurz.name
  virtual_network_name = azurerm_virtual_network.kurz.name
  address_prefixes     = ["10.0.3.0/24"]
  delegation {
    name = "app"
    service_delegation {
      name = "Microsoft.App/environments"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
      ]
    }
  }
}

resource "azurerm_private_dns_zone" "kurz" {
  name                = "kurz.postgres.database.azure.com"
  resource_group_name = azurerm_resource_group.kurz.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "kurz" {
  name                = "kurz-link"
  private_dns_zone_id = azurerm_private_dns_zone.kurz.id
  virtual_network_id  = azurerm_virtual_network.kurz.id
  depends_on          = [azurerm_subnet.kurz-db]
}
