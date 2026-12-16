# Za VM nam treba jos jedan provider: tls, koji pravi SSH kljuc
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# Sve resurse za VM drzimo u posebnoj grupi
resource "azurerm_resource_group" "main" {
  name     = "rg-terraform-${var.environment}"
  location = var.location
}
