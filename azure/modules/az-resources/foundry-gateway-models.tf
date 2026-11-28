# Foundry models published by the Azure AI Gateway: one provider (the Foundry account, called with the
# gateway managed identity), one model per chat deployment with a per-identity token limit, and one callable
# alias per model (callable name = deployment name, e.g. gpt-5.4). Embedding deployments are not published.
#
# Alias routing: the deployment first, then its optional fallback (foundry_deployments[*].fallback);
# every alias carries a daily cost limit per caller identity.

locals {
  foundry_endpoint = endswith(azurerm_cognitive_account.foundry.endpoint, "/") ? azurerm_cognitive_account.foundry.endpoint : "${azurerm_cognitive_account.foundry.endpoint}/"

  foundry_chat_deployments = { for name, d in var.foundry_deployments : name => d if d.kind == "chat" }
}

resource "azapi_resource" "ai_gateway_foundry_provider" {
  type      = "Microsoft.ApiManagement/aigateways/workspaces/modelProviders@${local.ai_gateway_children_api}"
  name      = azurerm_cognitive_account.foundry.name
  parent_id = local.ai_gateway_workspace_id

  body = {
    properties = {
      kind        = "Foundry"
      displayName = azurerm_cognitive_account.foundry.name
      foundry = {
        endpoint    = local.foundry_endpoint
        resourceIds = [azurerm_cognitive_account.foundry.id]
        authentication = {
          kind            = "ManagedIdentity"
          managedIdentity = { resource = "https://cognitiveservices.azure.com/" }
        }
      }
    }
  }

  schema_validation_enabled = false
  depends_on                = [azurerm_role_assignment.ai_gateway_foundry_user, azurerm_cognitive_deployment.foundry_model]
}

resource "azapi_resource" "ai_gateway_model" {
  for_each  = local.foundry_chat_deployments
  type      = "Microsoft.ApiManagement/aigateways/workspaces/modelProviders/models@${local.ai_gateway_children_api}"
  name      = each.key
  parent_id = azapi_resource.ai_gateway_foundry_provider.id

  body = {
    properties = {
      displayName        = each.key
      supportedEndpoints = ["/openai/v1/chat/completions", "/openai/v1/responses"]
      deployment = {
        resourceId   = azurerm_cognitive_deployment.foundry_model[each.key].id
        modelName    = each.key
        modelVersion = each.value.model_version
      }
      policies = [{
        type       = "tokenLimit"
        period     = "minute"
        count      = var.ai_gateway_tokens_per_minute
        counterKey = ["identity"]
      }]
    }
  }

  schema_validation_enabled = false
}

# Callable alias: registration alone leaves the runtime endpoints at 404.
resource "azapi_resource" "ai_gateway_alias" {
  for_each  = local.foundry_chat_deployments
  type      = "Microsoft.ApiManagement/aigateways/workspaces/aliases@${local.ai_gateway_children_api}"
  name      = replace(each.key, ".", "-")
  parent_id = local.ai_gateway_workspace_id

  body = {
    properties = {
      aliasName = each.key
      backendModels = concat(
        [{ resourceId = azapi_resource.ai_gateway_model[each.key].id, priority = 0 }],
        each.value.fallback == null ? [] : [{ resourceId = azapi_resource.ai_gateway_model[each.value.fallback].id, priority = 1 }]
      )
      selectionOrder = ["priority"]
      policies = [{
        type       = "costLimit"
        scope      = "resource"
        id         = "daily-budget"
        amount     = var.ai_gateway_daily_cost_limit
        period     = "day"
        counterKey = ["identity"]
      }]
    }
  }

  schema_validation_enabled = false
}
