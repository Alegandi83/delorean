# Monitoring of the Foundry platform: an Application Insights workbook over the AI traffic (Foundry project
# and Azure AI Gateway telemetry) and metric alerts on the Foundry resource, notified by e-mail.

locals {
  foundry_monitor_email = coalesce(var.foundry_monitor_email, lookup(var.tags, "Owner", null), "noreply@example.com")
}

resource "azurerm_monitor_action_group" "foundry" {
  name                = "ag-${var.deploy_id}-${var.deploy_env}-foundry-${var.deploy_ver}"
  resource_group_name = azurerm_resource_group.rg.name
  short_name          = "foundry"
  tags                = var.tags

  email_receiver {
    name                    = "owner"
    email_address           = local.foundry_monitor_email
    use_common_alert_schema = true
  }
}

# Token consumption above the hourly threshold.
resource "azurerm_monitor_metric_alert" "foundry_tokens" {
  name                = "alr-${var.deploy_id}-${var.deploy_env}-foundry-tokens-${var.deploy_ver}"
  resource_group_name = azurerm_resource_group.rg.name
  scopes              = [azurerm_cognitive_account.foundry.id]
  description         = "Tokens processed by ${azurerm_cognitive_account.foundry.name} above ${var.foundry_monitor_tokens_per_hour} in one hour."
  severity            = 2
  frequency           = "PT15M"
  window_size         = "PT1H"
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.CognitiveServices/accounts"
    metric_name      = "TokenTransaction"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = var.foundry_monitor_tokens_per_hour
  }

  action {
    action_group_id = azurerm_monitor_action_group.foundry.id
  }
}

# Server-side errors of the model deployments.
resource "azurerm_monitor_metric_alert" "foundry_errors" {
  name                = "alr-${var.deploy_id}-${var.deploy_env}-foundry-errors-${var.deploy_ver}"
  resource_group_name = azurerm_resource_group.rg.name
  scopes              = [azurerm_cognitive_account.foundry.id]
  description         = "Server errors of ${azurerm_cognitive_account.foundry.name} above ${var.foundry_monitor_errors_per_15m} in 15 minutes."
  severity            = 1
  frequency           = "PT5M"
  window_size         = "PT15M"
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.CognitiveServices/accounts"
    metric_name      = "ServerErrors"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = var.foundry_monitor_errors_per_15m
  }

  action {
    action_group_id = azurerm_monitor_action_group.foundry.id
  }
}

# Workbook "AI traffic": calls, failures and latency of the model calls, by model and by hour.
resource "azurerm_application_insights_workbook" "foundry" {
  name                = uuidv5("url", "${azurerm_application_insights.appi.id}/workbooks/foundry")
  resource_group_name = azurerm_resource_group.rg.name
  location            = local.secondary_location
  display_name        = "Foundry - AI traffic (${var.deploy_id}-${var.deploy_env}-${var.deploy_ver})"
  source_id           = lower(azurerm_application_insights.appi.id)
  category            = "workbook"
  tags                = var.tags

  data_json = jsonencode({
    version = "Notebook/1.0"
    items = [
      {
        type    = 1
        name    = "title"
        content = { json = "## AI traffic\nModel calls of the Foundry project and of the Azure AI Gateway (last 24 hours)." }
      },
      {
        type = 3
        name = "calls-by-hour"
        content = {
          version       = "KqlItem/1.0"
          title         = "Calls, failures and p95 latency by hour"
          queryType     = 0
          resourceType  = "microsoft.insights/components"
          visualization = "timechart"
          query         = <<-KQL
            dependencies
            | where timestamp > ago(24h)
            | summarize calls = count(), failures = countif(success == false), p95_ms = percentile(duration, 95) by bin(timestamp, 1h)
          KQL
        }
      },
      {
        type = 3
        name = "calls-by-model"
        content = {
          version       = "KqlItem/1.0"
          title         = "Calls and tokens by model"
          queryType     = 0
          resourceType  = "microsoft.insights/components"
          visualization = "table"
          query         = <<-KQL
            dependencies
            | where timestamp > ago(24h)
            | extend model = tostring(coalesce(customDimensions["gen_ai.request.model"], customDimensions["gen_ai.response.model"], target))
            | extend input_tokens = tolong(customDimensions["gen_ai.usage.input_tokens"]), output_tokens = tolong(customDimensions["gen_ai.usage.output_tokens"])
            | summarize calls = count(), failures = countif(success == false), input_tokens = sum(input_tokens), output_tokens = sum(output_tokens), avg_ms = avg(duration) by model
            | order by calls desc
          KQL
        }
      },
    ]
  })
}
