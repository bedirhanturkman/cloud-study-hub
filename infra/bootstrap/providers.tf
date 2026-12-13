provider "aws" {
  region = var.aws_region
}

provider "azurerm" {
  features {}

  subscription_id     = var.azure_subscription_id
  tenant_id           = var.azure_tenant_id
  use_cli             = true
  storage_use_azuread = true
}

data "aws_caller_identity" "current" {}

data "azurerm_client_config" "current" {}

output "aws_account_id" {
  description = "AWS account ID resolved from the active temporary CLI identity."
  value       = data.aws_caller_identity.current.account_id
}

output "azure_subscription_id" {
  description = "Azure subscription ID resolved from the active Azure CLI session."
  value       = data.azurerm_client_config.current.subscription_id
}

output "azure_tenant_id" {
  description = "Microsoft Entra tenant ID resolved from the active Azure CLI session."
  value       = data.azurerm_client_config.current.tenant_id
}

output "aws_state_bucket_name" {
  description = "Private AWS S3 bucket name for the Terraform state backend."
  value       = aws_s3_bucket.terraform_state.bucket
}

output "azure_state_storage_account_name" {
  description = "Azure Storage Account name for the Terraform state backend."
  value       = azurerm_storage_account.terraform_state.name
}
