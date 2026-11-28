# The AI services (Foundry, its project, the Azure AI Gateway, Log Analytics and
# Application Insights) live in the secondary region; everything else stays in resource_group_location.
locals {
  secondary_location = coalesce(var.secondary_location, azurerm_resource_group.rg.location)
}

# Microsoft Foundry resource (AIServices account with project management enabled)
resource "azurerm_cognitive_account" "foundry" {
  name                          = "msf-${var.deploy_id}-${var.deploy_env}-foundry-${var.deploy_ver}"
  location                      = local.secondary_location
  resource_group_name           = azurerm_resource_group.rg.name
  kind                          = "AIServices"
  sku_name                      = var.foundry_sku_name
  custom_subdomain_name         = "msf-${var.deploy_id}-${var.deploy_env}-foundry-${var.deploy_ver}"
  project_management_enabled    = true
  local_auth_enabled            = true # required to expose the API key
  public_network_access_enabled = true
  tags                          = var.tags

  identity {
    type = "SystemAssigned"
  }

  network_acls {
    default_action = "Allow"
  }
}

# Foundry project
resource "azurerm_cognitive_account_project" "foundry_project" {
  name                 = "prj-${var.deploy_id}-${var.deploy_env}-foundry-${var.deploy_ver}"
  cognitive_account_id = azurerm_cognitive_account.foundry.id
  location             = local.secondary_location
  display_name         = "prj-${var.deploy_id}-${var.deploy_env}-foundry-${var.deploy_ver}"
  description          = "Foundry project ${var.deploy_id}-${var.deploy_env}-${var.deploy_ver}"
  tags                 = var.tags

  identity {
    type = "SystemAssigned"
  }
}

# Connect Application Insights to the Foundry resource (tracing)
resource "azurerm_cognitive_account_connection_api_key" "foundry_appi" {
  depends_on           = [azurerm_cognitive_account_project.foundry_project]
  name                 = "con-${var.deploy_id}-${var.deploy_env}-appinsights-${var.deploy_ver}"
  cognitive_account_id = azurerm_cognitive_account.foundry.id
  category             = "AppInsights"
  target               = azurerm_application_insights.appi.id
  api_key              = azurerm_application_insights.appi.connection_string
  metadata = {
    ApiType    = "Azure"
    ResourceId = azurerm_application_insights.appi.id
  }
}
