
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
  description = "(Required) The component name of the deployment: fungodata"
}

variable "metastore_id" {
  type        = string
  description = "the id of the metastore"
}

variable "workspace_url" {
  type        = string
  description = "the url of the workspace"
}

variable "budget_policy_id" {
  type        = string
  description = "the id of the workspace budget policy"
}

variable "adls_path" {
  type        = string
  description = "The ADLS path of the workspace storage external location"
}

variable "github_usr" {
  type        = string
  description = "Github user to link databricks workspace to github"
  sensitive   = true
  default     = null
}
variable "github_tkn" {
  type        = string
  description = "Github token to link databricks workspace to github"
  sensitive   = true
  default     = null
}


# ---------------------------------------------------------------------------
# Microsoft Foundry (from az-resources) referenced by AI Gateway
# ---------------------------------------------------------------------------
variable "foundry_name" {
  type        = string
  description = "Name of the Azure Foundry resource (e.g. msf-ag83-cm-foundry-001); used as model provider service id"
}

variable "foundry_services_endpoint" {
  type        = string
  description = "Foundry resource base URL, e.g. https://msf-ag83-cm-foundry-001.services.ai.azure.com"
}

variable "foundry_api_key" {
  type        = string
  description = "API key of the Foundry resource"
  sensitive   = true
}

variable "foundry_deployment_names" {
  type        = list(string)
  description = "Model deployments on the Foundry resource (e.g. [\"gpt-5.4\"]); one AI Gateway model service is registered per deployment"
  default     = []
}

variable "ai_gateway_schema" {
  type        = string
  description = "UC schema hosting AI Gateway provider and model services, in the form <catalog>.<schema>"
  default     = "platform_catalog.ai_provider"
}

variable "ai_gateway_native_api_types" {
  type        = list(string)
  description = "Provider-native API types exposed for each Foundry model target"
  default     = ["openai/v1/chat/completions", "openai/v1/responses"]
}
