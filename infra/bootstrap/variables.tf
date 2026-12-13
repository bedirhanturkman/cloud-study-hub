variable "aws_region" {
  description = "AWS region used for bootstrap resources."
  type        = string
  default     = "eu-north-1"
}

variable "azure_subscription_id" {
  description = "Azure subscription ID. Prefer ARM_SUBSCRIPTION_ID or a local uncommitted tfvars file."
  type        = string
  default     = null
  nullable    = true
}

variable "azure_tenant_id" {
  description = "Microsoft Entra tenant ID. Prefer ARM_TENANT_ID or a local uncommitted tfvars file."
  type        = string
  default     = null
  nullable    = true
}

variable "azure_location" {
  description = "Azure region used for the remote Terraform state resource group and storage account."
  type        = string
  default     = "westeurope"
}

variable "azure_storage_location" {
  description = "Azure region used for the state Storage Account. Kept separate from the existing resource group location because subscription eligibility can differ by resource type and region."
  type        = string
  default     = "northeurope"
}
