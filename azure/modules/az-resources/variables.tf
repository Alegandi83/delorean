variable "tenant_id" {
  type        = string
  description = "Azure tentant ID, required for key vault"
}

variable "resource_group_location" {
  type        = string
  description = "Location for all resources."
  default     = "eastus"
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
  description = "Model deployments on the Foundry resource, keyed by deployment name. capacity is in units of 1K TPM."
  type = map(object({
    model_name             = string
    model_version          = string
    format                 = optional(string, "OpenAI")
    sku_name               = optional(string, "GlobalStandard")
    capacity               = optional(number, 100)
    version_upgrade_option = optional(string, "OnceNewDefaultVersionAvailable")
    rai_policy_name        = optional(string, "Microsoft.DefaultV2")
  }))
  default = {
    "gpt-5.4" = {
      model_name    = "gpt-5.4"
      model_version = "2026-03-05"
      capacity      = 100
    }
  }
}
