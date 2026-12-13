terraform {
  backend "azurerm" {
    storage_account_name = "cshstate1jzpe9no"
    container_name       = "tfstate"
    key                  = "application/azure/terraform.tfstate"
    use_azuread_auth     = true
  }
}
