# Azure AI Gateway telemetry in the Application Insights of the Foundry project (Foundry > Traces).
resource "azapi_resource" "ai_gateway_telemetry" {
  type      = "Microsoft.ApiManagement/aigateways/workspaces/telemetryExporters@${local.ai_gateway_children_api}"
  name      = azurerm_application_insights.appi.name
  parent_id = local.ai_gateway_workspace_id

  body = {
    properties = {
      telemetryExporterType = "ApplicationInsights"
      payloadCapture        = false
      applicationInsights = {
        connectionString = azurerm_application_insights.appi.connection_string
        resourceId       = azurerm_application_insights.appi.id
      }
    }
  }

  schema_validation_enabled = false
}
