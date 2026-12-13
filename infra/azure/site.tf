terraform {
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "= 4.81.0" }
  }
}
provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
  storage_use_azuread             = true
}
resource "azurerm_storage_account" "site" {
  name                            = "cshweb1jzpe9no"
  resource_group_name             = "cloud-study-hub-app"
  location                        = "northeurope"
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
}
resource "azurerm_storage_account_static_website" "site" {
  storage_account_id = azurerm_storage_account.site.id
  index_document     = "index.html"
  error_404_document = "index.html"
}
output "frontend_origin" { value = trimsuffix(azurerm_storage_account.site.primary_web_endpoint, "/") }
output "site_account" { value = azurerm_storage_account.site.name }
