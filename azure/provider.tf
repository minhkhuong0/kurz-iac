terraform {
  backend "http" {
  }
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>5.16.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~>5.30.0"
    }
  }
  required_version = "~>1.13.10"
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}

variable "cloudflare_api_token" {
  type      = string
  sensitive = true
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}
