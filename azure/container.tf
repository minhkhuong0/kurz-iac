variable "location" {
  type = string
}

resource "azurerm_resource_group" "kurz" {
  name     = "kurz"
  location = var.location
}

resource "azurerm_container_app_environment" "kurz" {
  name                     = "kurz-env"
  location                 = azurerm_resource_group.kurz.location
  resource_group_name      = azurerm_resource_group.kurz.name
  infrastructure_subnet_id = azurerm_subnet.kurz-app.id
  lifecycle {
    ignore_changes = [
      workload_profile,
    ]
  }
}

resource "azurerm_container_app" "kurz" {
  name                         = "kurz"
  container_app_environment_id = azurerm_container_app_environment.kurz.id
  resource_group_name          = azurerm_resource_group.kurz.name
  revision_mode                = "Single"

  template {
    container {
      name   = "kurz"
      image  = "forge.nhmk.de/khuong/kurz:76c289d76492cb2369434ee435e7725e2fd8c50f"
      cpu    = 0.25
      memory = "0.5Gi"
      env {
        name  = "POSTGRESQL_URL"
        value = "postgres://kurz:${var.pg_password}@${azurerm_postgresql_flexible_server.kurz.fqdn}/kurz"
      }
    }
  }
  ingress {
    external_enabled = true
    target_port      = 4392
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  depends_on = [azurerm_postgresql_flexible_server.kurz]

  lifecycle {
    ignore_changes = [
      workload_profile_name,
    ]
  }
}

resource "azurerm_container_app_custom_domain" "cloudflare" {
  name                                     = var.url
  container_app_id                         = azurerm_container_app.kurz.id
  container_app_environment_certificate_id = azurerm_container_app_environment_managed_certificate.cloudflare.id
  certificate_binding_type                 = "SniEnabled"
}

resource "azurerm_container_app_environment_managed_certificate" "cloudflare" {
  name                         = "kurz-cert"
  container_app_environment_id = azurerm_container_app_environment.kurz.id
  subject_name                 = var.url
  domain_control_validation    = "CNAME"
  depends_on = [
    cloudflare_dns_record.cname,
    cloudflare_dns_record.asuid,
  ]
}
