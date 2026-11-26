# Application Insights (workspace-based): tracing/monitoring for the Foundry project
resource "azurerm_application_insights" "appi" {
  name                = "appi-${var.deploy_id}-${var.deploy_env}-appinsights-${var.deploy_ver}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  workspace_id        = azurerm_log_analytics_workspace.law.id
  application_type    = "web"
  retention_in_days   = var.app_insights_retention_in_days
  tags                = var.tags
}
