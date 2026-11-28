output "sql_server_name" {
  value = azurerm_mssql_server.server.name
}

output "sql_database_name" {
  value = azurerm_mssql_database.db.name
}

output "postgresql_server_name" {
  value = azurerm_postgresql_flexible_server.psqlserver.name
}

output "postgresql_database_name" {
  value = azurerm_postgresql_flexible_server_database.psqldatabase.name
}

output "eh_namespace" {
  value = azurerm_eventhub_namespace.eh_namespace.name
}

output "eh_entityname" {
  value = azurerm_eventhub.eh.name
}

output "eh_accessKeyName" {
  value = azurerm_eventhub_authorization_rule.eh_auth_rule.name
}

output "eh_accessKeyValue" {
  value = azurerm_eventhub_authorization_rule.eh_auth_rule.primary_key
}

output "ih_namespace" {
  # extract the namespace name from the event hub endpoint
  value = regex(
    "^sb://([^\\.]+)\\.servicebus\\.windows\\.net/?$",
    azurerm_iothub.ih_namespace.event_hub_events_endpoint
  )[0]

}

output "ih_entityname" {
  value = azurerm_iothub.ih_namespace.name
}

output "ih_accessKeyName" {
  value = data.azurerm_iothub_shared_access_policy.iothubowner.name
}

output "ih_accessKeyValue" {
  value = data.azurerm_iothub_shared_access_policy.iothubowner.primary_key
}

output "ih_event_hub_events_endpoint" {
  value = azurerm_iothub.ih_namespace.event_hub_events_endpoint
}


output "ih_service_connection_string" {
  value = data.azurerm_iothub_shared_access_policy.iothubowner.primary_connection_string
}

output "log_analytics_workspace_id" {
  value = azurerm_log_analytics_workspace.law.id
}

output "app_insights_connection_string" {
  value     = azurerm_application_insights.appi.connection_string
  sensitive = true
}

output "foundry_name" {
  value = azurerm_cognitive_account.foundry.name
}

output "foundry_endpoint" {
  value = azurerm_cognitive_account.foundry.endpoint
}

output "foundry_services_endpoint" {
  description = "Foundry resource host (base URL used by the AI Gateway Microsoft Foundry provider)"
  value       = "https://${azurerm_cognitive_account.foundry.custom_subdomain_name}.services.ai.azure.com"
}

output "foundry_openai_endpoint" {
  value = "https://${azurerm_cognitive_account.foundry.custom_subdomain_name}.openai.azure.com/"
}

output "foundry_project_name" {
  value = azurerm_cognitive_account_project.foundry_project.name
}

output "foundry_project_endpoint" {
  value = azurerm_cognitive_account_project.foundry_project.endpoints["AI Foundry API"]
}

output "foundry_api_key" {
  value     = azurerm_cognitive_account.foundry.primary_access_key
  sensitive = true
}

output "foundry_deployment_names" {
  description = "Chat deployments (published as Unity AI Gateway model services); embedding deployments excluded"
  value       = [for name, d in var.foundry_deployments : azurerm_cognitive_deployment.foundry_model[name].name if d.kind == "chat"]
}

output "foundry_embedding_deployment_names" {
  value = [for name, d in var.foundry_deployments : azurerm_cognitive_deployment.foundry_model[name].name if d.kind == "embedding"]
}

output "foundry_project_id" {
  value = azurerm_cognitive_account_project.foundry_project.id
}

output "secondary_location" {
  description = "Region of the AI services (Foundry, Azure AI Gateway, Log Analytics, Application Insights)"
  value       = local.secondary_location
}

output "ai_gateway_name" {
  value = azapi_resource.ai_gateway.name
}

output "ai_gateway_connection_name" {
  description = "Foundry project connection to the Azure AI Gateway: agents use <connection>/<model>"
  value       = azapi_resource.foundry_ai_gateway_connection.name
}

output "ai_gateway_url" {
  description = "Foundry models through the Azure AI Gateway (OpenAI v1 API)"
  value       = local.ai_gateway_models_url
}
