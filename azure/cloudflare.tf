variable "cloudflare_zone_id" {
  type = string
}

variable "url" {
  type = string
}

resource "cloudflare_dns_record" "cname" {
  zone_id = var.cloudflare_zone_id
  name    = var.url
  type    = "CNAME"
  ttl     = 3600
  content = azurerm_container_app.kurz.ingress[0].fqdn
}

resource "cloudflare_dns_record" "asuid" {
  zone_id = var.cloudflare_zone_id
  name    = "asuid.${var.url}"
  type    = "TXT"
  ttl     = 3600
  content = azurerm_container_app.kurz.custom_domain_verification_id
}
