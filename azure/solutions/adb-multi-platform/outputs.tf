output "foundry_gateway_url" {
  description = "Foundry models through the Azure AI Gateway (OpenAI v1 API)"
  value       = module.slq-database.ai_gateway_url
}

# Foundry platform references for the applications (e.g. ag83-iveco-dad-automotive)
output "foundry_location" {
  value = module.slq-database.secondary_location
}

output "foundry_project_id" {
  value = module.slq-database.foundry_project_id
}

output "foundry_project_endpoint" {
  value = module.slq-database.foundry_project_endpoint
}

output "foundry_gateway_connection" {
  description = "Foundry project connection to the Azure AI Gateway: agents use <connection>/<model>"
  value       = module.slq-database.ai_gateway_connection_name
}

output "foundry_chat_models" {
  value = module.slq-database.foundry_deployment_names
}

output "foundry_embedding_models" {
  value = module.slq-database.foundry_embedding_deployment_names
}
