# Model deployments on the Foundry resource (e.g. gpt-5.4), protected by the baseline guardrail
# (foundry-guardrails.tf) unless a deployment names its own policy.
resource "azurerm_cognitive_deployment" "foundry_model" {
  for_each   = var.foundry_deployments
  depends_on = [azurerm_cognitive_account_project.foundry_project]

  name                   = each.key
  cognitive_account_id   = azurerm_cognitive_account.foundry.id
  version_upgrade_option = each.value.version_upgrade_option
  rai_policy_name        = coalesce(each.value.rai_policy_name, azurerm_cognitive_account_rai_policy.foundry_baseline.name)

  model {
    format  = each.value.format
    name    = each.value.model_name
    version = each.value.model_version
  }

  sku {
    name     = each.value.sku_name
    capacity = each.value.capacity
  }
}
