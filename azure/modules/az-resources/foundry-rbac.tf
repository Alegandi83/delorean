# Data-plane access to the Foundry project (portal, Agents, Entra ID calls).
# The Azure portal grants "Foundry User" to the creator automatically; here it is
# granted to the deploying principal plus any additional principal in
# var.foundry_project_user_object_ids.
data "azurerm_client_config" "current" {}

locals {
  foundry_project_users = toset(concat(
    [data.azurerm_client_config.current.object_id],
    var.foundry_project_user_object_ids
  ))
}

resource "azurerm_role_assignment" "foundry_project_user" {
  for_each             = local.foundry_project_users
  scope                = azurerm_cognitive_account_project.foundry_project.id
  role_definition_name = "Foundry User"
  principal_id         = each.value
}
