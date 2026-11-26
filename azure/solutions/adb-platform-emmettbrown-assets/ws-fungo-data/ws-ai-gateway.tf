# Unity AI Gateway: Microsoft Foundry provider + one model service per Foundry deployment
locals {
  # msf-<deploy_id>-<foundry_env>-foundry-<ver>  ->  msf-<deploy_id>-<foundry_env>-<deployment>-<ver>
  # (periods are not allowed in AI Gateway names: gpt-5.4 -> gpt-54)
  foundry_model_services = {
    for d in var.foundry_deployment_names :
    d => replace(var.foundry_name, "-foundry-", "-${replace(d, ".", "")}-")
  }
}

resource "databricks_ai_gateway_model_provider_service" "foundry" {
  parent                    = "schemas/${var.ai_gateway_schema}"
  model_provider_service_id = var.foundry_name
  comment                   = "Microsoft Foundry ${var.foundry_name} (managed by delorean)"

  config = {
    provider_type            = "EXTERNAL_MODEL_PROVIDER_TYPE_MICROSOFT_FOUNDRY"
    allow_all_targets        = true
    forward_headers          = true
    forward_query_parameters = true
    forward_unmanaged_paths  = true

    microsoft_foundry = {
      direct = {
        base_url = var.foundry_services_endpoint
        api_key  = { plaintext = var.foundry_api_key }
      }
    }
  }
}

resource "databricks_ai_gateway_model_service" "foundry" {
  for_each         = local.foundry_model_services
  parent           = "schemas/${var.ai_gateway_schema}"
  model_service_id = each.value
  comment          = "${each.key} on ${var.foundry_name} (managed by delorean)"

  config = {
    routing = {
      destinations = [{
        name               = var.foundry_name
        destination_type   = "DESTINATION_TYPE_EXTERNAL_FOUNDATION_MODEL"
        traffic_percentage = 100
        external_model_config = {
          model_provider_service = databricks_ai_gateway_model_provider_service.foundry.name
          target = {
            model            = each.key
            native_api_types = var.ai_gateway_native_api_types
          }
        }
      }]
    }
  }
}
