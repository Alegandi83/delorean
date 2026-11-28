# Azure AI Gateway of the Foundry project (Foundry > Manage > Gateways).
#
# The Gateways tab of Foundry lists only Azure AI Gateway resources (Microsoft.ApiManagement/aigateways),
# the AI-dedicated resource of the API Management family; a classic API Management service
# (Microsoft.ApiManagement/service) never appears there. Layout as in the official sample
# github.com/microsoft-foundry/foundry-samples/.../01-connections/ai-gateway-tier (validated in Sweden Central):
#
#   gateway (2026-11-01, SKU Standard, system-assigned identity, Foundry User on the Foundry account)   this file
#     └ workspace "default" (created by the service)
#         ├ model provider "Foundry", one model per chat deployment, one alias per model      foundry-gateway-models.tf
#         └ telemetry exporter -> the Application Insights of the Foundry project            foundry-gateway-telemetry.tf
#     └ runtime API key + project connection "ModelGateway" (Admin-connected models)        foundry-gateway-connection.tf
#
# Workspace children use 2026-09-01-preview: on 2026-11-11 the November contract was still rejected for them.

locals {
  ai_gateway_name         = "aigw-${var.deploy_id}-${var.deploy_env}-gw-${var.deploy_ver}"
  ai_gateway_api          = "2026-11-01"
  ai_gateway_children_api = "2026-09-01-preview"
  ai_gateway_workspace_id = "${azapi_resource.ai_gateway.id}/workspaces/default"
  ai_gateway_hostname     = azapi_resource.ai_gateway.output.properties.frontend.defaultHostname
  ai_gateway_models_url   = "https://${local.ai_gateway_hostname}/default/models/openai/v1"
}

resource "azapi_resource" "ai_gateway" {
  type      = "Microsoft.ApiManagement/aigateways@${local.ai_gateway_api}"
  name      = local.ai_gateway_name
  parent_id = azurerm_resource_group.rg.id
  location  = local.secondary_location
  tags      = var.tags

  identity {
    type = "SystemAssigned"
  }

  body = {
    sku        = { name = var.ai_gateway_sku_name }
    properties = {}
  }

  schema_validation_enabled = false
  response_export_values    = ["properties.frontend.defaultHostname"]
}

# The gateway calls Foundry with its own managed identity (no keys towards the backend).
resource "azurerm_role_assignment" "ai_gateway_foundry_user" {
  scope                = azurerm_cognitive_account.foundry.id
  role_definition_name = "Foundry User"
  principal_id         = azapi_resource.ai_gateway.identity[0].principal_id
  principal_type       = "ServicePrincipal"
}
