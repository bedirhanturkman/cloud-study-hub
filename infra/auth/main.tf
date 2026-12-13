terraform {
  required_version = ">= 1.10, < 2.0"
  backend "s3" {
    bucket       = "cloud-study-hub-tf-state-1jzpe9no"
    key          = "auth/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
  required_providers {
    azuread = { source = "hashicorp/azuread", version = "~> 3.0" }
  }
}
provider "azuread" {
  tenant_id = "b8b7ef8c-e69e-47a0-a46a-64c5436ee347"
  use_cli   = true
}
data "azuread_client_config" "operator" {}
variable "production_origin" {
  type        = string
  default     = "https://cshweb1jzpe9no.z16.web.core.windows.net"
  description = "Verified HTTPS Azure Static Website origin without a trailing slash."
  validation {
    condition     = var.production_origin == null ? true : can(regex("^https://[a-z0-9]+([.][a-z0-9-]+)*[.]web[.]core[.]windows[.]net$", var.production_origin))
    error_message = "Use the exact Azure static website origin without a path."
  }
}
locals {
  scope_id = "7da4cc36-f2b2-49e1-a893-30d1161e1651"
}
resource "azuread_application" "api" {
  display_name     = "CloudStudyHub-API"
  sign_in_audience = "AzureADMyOrg"
  owners           = [data.azuread_client_config.operator.object_id]
  api {
    requested_access_token_version = 2
    oauth2_permission_scope {
      id                         = local.scope_id
      type                       = "User"
      enabled                    = true
      value                      = "access_as_user"
      admin_consent_display_name = "Use Cloud Study Hub"
      admin_consent_description  = "Access the study planner on behalf of the signed-in user."
      user_consent_display_name  = "Use your study planner"
      user_consent_description   = "Manage your tasks and study files."
    }
  }
  lifecycle { ignore_changes = [identifier_uris] }
}
resource "azuread_application_identifier_uri" "api" {
  application_id = azuread_application.api.id
  identifier_uri = "api://${azuread_application.api.client_id}"
}
resource "azuread_application" "frontend" {
  display_name     = "CloudStudyHub-Frontend"
  sign_in_audience = "AzureADMyOrg"
  owners           = [data.azuread_client_config.operator.object_id]
  single_page_application {
    redirect_uris = var.production_origin == null ? ["http://localhost:5173/"] : ["http://localhost:5173/", "${var.production_origin}/"]
  }
  required_resource_access {
    resource_app_id = azuread_application.api.client_id
    resource_access {
      id   = local.scope_id
      type = "Scope"
    }
  }
}
resource "azuread_application_pre_authorized" "frontend" {
  application_id       = azuread_application.api.id
  authorized_client_id = azuread_application.frontend.client_id
  permission_ids       = [local.scope_id]
}
output "frontend_client_id" { value = azuread_application.frontend.client_id }
output "api_scope" { value = "${azuread_application_identifier_uri.api.identifier_uri}/access_as_user" }
output "jwt_issuer" { value = "https://login.microsoftonline.com/${data.azuread_client_config.operator.tenant_id}/v2.0" }
output "jwt_audience" { value = azuread_application.api.client_id }
