variable "tenant_id" {
  type        = string
  description = "Azure tentant ID, required for key vault"
}

variable "resource_group_location" {
  type        = string
  description = "Location for all resources."
  default     = "eastus"
}

variable "secondary_location" {
  type        = string
  description = "Secondary region, used only by the AI services (Foundry, Azure AI Gateway, Log Analytics, Application Insights). null = resource_group_location."
  default     = null
}

variable "deploy_id" {
  type        = string
  description = "(Required) The global unique identifier for the owner of deployment: e.g. ag83"
}

variable "deploy_env" {
  type        = string
  description = "(Required) The environment for the deployment: e.g. tf"
}

variable "deploy_prj" {
  type        = string
  description = "(Required) The prject name for the deployment: e.g. test"
}

variable "deploy_ver" {
  type        = string
  description = "(Required) The version for the deployment: e.g. 001"
}

variable "component_name" {
  type        = string
  description = "(Required) The name of the component: e.g. sources"
}

variable "admin_username" {
  type        = string
  description = "The administrator username of the SQL logical server."
  default     = "azureadmin"
}

variable "admin_password" {
  type        = string
  description = "The administrator password of the SQL logical server."
  sensitive   = true
  default     = null
}

variable "tags" {
  type        = map(string)
  description = "(Required) Map of tags to attach to resources"
  default     = {}
}

# ---------------------------------------------------------------------------
# Observability (Log Analytics + Application Insights)
# ---------------------------------------------------------------------------
variable "log_analytics_retention_in_days" {
  type        = number
  description = "Retention (days) of the Log Analytics workspace."
  default     = 30
}

variable "app_insights_retention_in_days" {
  type        = number
  description = "Retention (days) of Application Insights."
  default     = 90
}

# ---------------------------------------------------------------------------
# Microsoft Foundry
# ---------------------------------------------------------------------------
variable "foundry_sku_name" {
  type        = string
  description = "SKU of the Foundry (AIServices) resource."
  default     = "S0"
}

variable "foundry_project_user_object_ids" {
  type        = list(string)
  description = "Additional Entra object IDs granted the Foundry User role on the Foundry project (the deploying principal is always included)."
  default     = []
}

variable "foundry_deployments" {
  description = <<-EOT
    Model deployments on the Foundry resource, keyed by deployment name. capacity is in units of 1K TPM.
    kind: "chat" deployments are published by the Azure AI Gateway (and as Unity AI Gateway model services);
    "embedding" deployments stay on the Foundry resource only (e.g. Foundry memory, RAG).
    fallback: chat deployment used by the gateway alias after this one (null = no fallback).
    rai_policy_name: content filter policy; null = the baseline guardrail of the platform.
  EOT
  type = map(object({
    model_name             = string
    model_version          = string
    format                 = optional(string, "OpenAI")
    sku_name               = optional(string, "GlobalStandard")
    capacity               = optional(number, 100)
    version_upgrade_option = optional(string, "OnceNewDefaultVersionAvailable")
    rai_policy_name        = optional(string)
    kind                   = optional(string, "chat")
    fallback               = optional(string)
  }))
  default = {
    "gpt-5.4" = {
      model_name    = "gpt-5.4"
      model_version = "2026-03-05"
      capacity      = 100
      fallback      = "gpt-5.4-mini"
    }
    "gpt-5.4-mini" = {
      model_name    = "gpt-5.4-mini"
      model_version = "2026-03-17"
      capacity      = 100
    }
    "model-router" = {
      model_name    = "model-router"
      model_version = "2025-11-18"
      capacity      = 50
    }
    "mistral-large-3" = {
      model_name    = "Mistral-Large-3"
      model_version = "1"
      format        = "Mistral AI"
      capacity      = 50
    }
    "text-embedding-3-large" = {
      model_name    = "text-embedding-3-large"
      model_version = "1"
      capacity      = 100
      kind          = "embedding"
    }
  }

  validation {
    condition     = alltrue([for d in values(var.foundry_deployments) : contains(["chat", "embedding"], d.kind)])
    error_message = "foundry_deployments[*].kind must be \"chat\" or \"embedding\"."
  }

  validation {
    condition = alltrue([
      for d in values(var.foundry_deployments) :
      d.fallback == null ? true : try(var.foundry_deployments[d.fallback].kind == "chat", false)
    ])
    error_message = "foundry_deployments[*].fallback must name another chat deployment."
  }
}

variable "foundry_guardrail_severity" {
  type        = string
  description = "Severity from which the baseline guardrail blocks harmful content (Low, Medium, High)."
  default     = "Medium"
}

# ---------------------------------------------------------------------------
# Azure AI Gateway (Microsoft.ApiManagement/aigateways) of the Foundry project
# ---------------------------------------------------------------------------
variable "ai_gateway_sku_name" {
  type        = string
  description = "SKU of the Azure AI Gateway (the standalone gateway accepts Standard)."
  default     = "Standard"
}

variable "ai_gateway_tokens_per_minute" {
  type        = number
  description = "Token limit per caller identity applied by the AI Gateway to each published model."
  default     = 50000
}

variable "ai_gateway_daily_cost_limit" {
  type        = number
  description = "Estimated daily spend per caller identity allowed by each AI Gateway alias (costLimit policy)."
  default     = 20
}

# ---------------------------------------------------------------------------
# Foundry monitoring (workbook + metric alerts)
# ---------------------------------------------------------------------------
variable "foundry_monitor_email" {
  type        = string
  description = "E-mail notified by the Foundry alerts. null = tags[\"Owner\"]."
  default     = null
}

variable "foundry_monitor_tokens_per_hour" {
  type        = number
  description = "Alert threshold: tokens processed by the Foundry resource in one hour."
  default     = 2000000
}

variable "foundry_monitor_errors_per_15m" {
  type        = number
  description = "Alert threshold: server errors of the Foundry resource in 15 minutes."
  default     = 10
}
