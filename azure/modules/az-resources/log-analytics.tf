# Log Analytics workspace: backing store for Application Insights (workspace-based)
resource "azurerm_log_analytics_workspace" "law" {
  name                = "log-${var.deploy_id}-${var.deploy_env}-loganalytics-${var.deploy_ver}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_analytics_retention_in_days
  tags                = var.tags
}
