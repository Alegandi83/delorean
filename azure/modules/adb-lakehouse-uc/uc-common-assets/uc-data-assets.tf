resource "databricks_catalog" "bronze-catalog" {
  metastore_id  = var.metastore_id
  name          = "platform_catalog"
  comment       = "this catalog is for the bronze layer"
  force_destroy = true
}

resource "databricks_schema" "bronze_source1-schema" {
  depends_on    = [databricks_catalog.bronze-catalog]
  catalog_name  = databricks_catalog.bronze-catalog.name
  name          = "platform_schema"
  force_destroy = true
}

# AI observability & AI provider schemas
locals {
  platform_ai_schemas = {
    mlf_tracing = "Traces ingested by MLflow (e.g. external models instrumented with OpenTelemetry)"
    app_tracing = "Traces produced by applications"
    aig_tracing = "Traces produced by AI models governed by AI Gateway"
    ai_provider = "Assets related to AI providers referenced by AI Gateway (e.g. Microsoft Foundry)"
  }
}

resource "databricks_schema" "platform_ai_schemas" {
  for_each      = local.platform_ai_schemas
  depends_on    = [databricks_catalog.bronze-catalog]
  catalog_name  = databricks_catalog.bronze-catalog.name
  name          = each.key
  comment       = each.value
  force_destroy = true
}
