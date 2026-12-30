variable "pg_password" {
  type = string
}

resource "azurerm_postgresql_flexible_server" "kurz" {
  name                          = "kurz-psql"
  resource_group_name           = azurerm_resource_group.kurz.name
  location                      = azurerm_resource_group.kurz.location
  version                       = "18"
  delegated_subnet_id           = azurerm_subnet.kurz.id
  private_dns_zone_id           = azurerm_private_dns_zone.kurz.id
  public_network_access_enabled = false
  administrator_login           = "kurz"
  administrator_password        = var.pg_password

  storage_mb   = 32768
  storage_tier = "P4"

  sku_name   = "B_Standard_B2ats_v2"
  depends_on = [azurerm_private_dns_zone_virtual_network_link.kurz]

  lifecycle {
    ignore_changes = [
      zone,
    ]
  }
}

resource "azurerm_postgresql_flexible_server_database" "kurz" {
  name      = "kurz"
  server_id = azurerm_postgresql_flexible_server.kurz.id

  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      workload_profile_name,
    ]
  }
}
