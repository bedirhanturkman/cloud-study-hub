resource "azurerm_resource_group" "identity" {
  name     = "cloud-study-hub-identity"
  location = "northeurope"
}
resource "azurerm_resource_group" "app" {
  name     = "cloud-study-hub-app"
  location = "northeurope"
}
data "azurerm_client_config" "operator" {}
resource "azurerm_user_assigned_identity" "ci" {
  for_each            = local.environments
  name                = "cloud-study-hub-ci-${each.key}"
  location            = azurerm_resource_group.identity.location
  resource_group_name = azurerm_resource_group.identity.name
}
resource "azurerm_federated_identity_credential" "github" {
  for_each            = local.environments
  name                = "github-${each.key}"
  resource_group_name = azurerm_resource_group.identity.name
  parent_id           = azurerm_user_assigned_identity.ci[each.key].id
  issuer              = local.issuer
  audience            = ["api://AzureADTokenExchange"]
  subject             = "${local.subject}${each.key}"
}
resource "azurerm_role_assignment" "frontend" {
  for_each             = local.environments
  scope                = "${azurerm_resource_group.app.id}/providers/Microsoft.Storage/storageAccounts/cshweb1jzpe9no"
  principal_id         = azurerm_user_assigned_identity.ci[each.key].principal_id
  role_definition_name = each.key == "plan" ? "Reader" : "Storage Account Contributor"
  principal_type       = "ServicePrincipal"
}
resource "azurerm_role_assignment" "state" {
  for_each             = local.environments
  scope                = "/subscriptions/${data.azurerm_client_config.operator.subscription_id}/resourceGroups/cloud-study-hub-tfstate/providers/Microsoft.Storage/storageAccounts/cshstate1jzpe9no/blobServices/default/containers/tfstate"
  principal_id         = azurerm_user_assigned_identity.ci[each.key].principal_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_type       = "ServicePrincipal"
}
resource "azurerm_role_assignment" "publish" {
  scope                = "${azurerm_resource_group.app.id}/providers/Microsoft.Storage/storageAccounts/cshweb1jzpe9no/blobServices/default/containers/$web"
  principal_id         = azurerm_user_assigned_identity.ci["production"].principal_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_type       = "ServicePrincipal"
}
output "azure_client_ids" { value = { for k, i in azurerm_user_assigned_identity.ci : k => i.client_id } }
