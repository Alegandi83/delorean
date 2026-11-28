# Azure AI Gateway enabled on the Foundry project: a runtime key of the gateway and the project connection
# "ModelGateway" (Admin-connected models). Agents reference the models as <connection>/<model>.

locals {
  # Models listed by the connection (static list, no discovery call): the chat models of the gateway.
  # The gateway exposes the OpenAI v1 contract for every model, hence format OpenAI.
  ai_gateway_static_models = [
    for name, d in local.foundry_chat_deployments : {
      name       = name
      properties = { model = { name = name, version = d.model_version, format = "OpenAI" } }
    }
  ]
}

# Runtime key of the Foundry project connection (the value is never exported as an output).
resource "azapi_resource" "ai_gateway_key_foundry" {
  type      = "Microsoft.ApiManagement/aigateways/apiKeys@${local.ai_gateway_children_api}"
  name      = azurerm_cognitive_account_project.foundry_project.name
  parent_id = azapi_resource.ai_gateway.id

  body = {
    properties = { displayName = "Foundry project ${azurerm_cognitive_account_project.foundry_project.name}" }
  }

  schema_validation_enabled = false
}

data "azapi_resource_action" "ai_gateway_key_foundry_secrets" {
  type                             = "Microsoft.ApiManagement/aigateways/apiKeys@${local.ai_gateway_children_api}"
  resource_id                      = azapi_resource.ai_gateway_key_foundry.id
  action                           = "listSecrets"
  method                           = "POST"
  sensitive_response_export_values = ["primaryKey"]
}

resource "azapi_resource" "foundry_ai_gateway_connection" {
  type      = "Microsoft.CognitiveServices/accounts/projects/connections@2025-04-01-preview"
  name      = "con-${var.deploy_id}-${var.deploy_env}-aigw-${var.deploy_ver}"
  parent_id = azurerm_cognitive_account_project.foundry_project.id

  body = {
    properties = {
      category      = "ModelGateway"
      target        = local.ai_gateway_models_url
      authType      = "ApiKey"
      isSharedToAll = false # project-scoped connection: the service stores false anyway
      credentials   = { key = data.azapi_resource_action.ai_gateway_key_foundry_secrets.sensitive_output.primaryKey }
      metadata = {
        models           = jsonencode(local.ai_gateway_static_models)
        deploymentInPath = "false" # v1 API: the model name travels in the request body
        authHeaderName   = "api-key"
        authHeaderFormat = "{api_key}"
        customHeaders    = "{}"
      }
    }
  }

  schema_validation_enabled = false
  depends_on                = [azapi_resource.ai_gateway_alias]
}
