# Baseline guardrail (content filter policy) of the Foundry resource, applied to every model deployment
# unless the deployment names its own policy (foundry_deployments[*].rai_policy_name).
#   - harm categories (hate, sexual, violence, self-harm) blocked from severity var.foundry_guardrail_severity,
#     on prompts and completions;
#   - Prompt Shields: jailbreak and indirect attacks (injection through documents and tool results) blocked;
#   - protected material (text and code) blocked in completions.
# Solution-specific rules (e.g. blocklists of business terms) belong to the applications, not to the platform.

locals {
  foundry_guardrail_name = "rai-${var.deploy_id}-${var.deploy_env}-baseline-${var.deploy_ver}"

  foundry_guardrail_harms = flatten([
    for source in ["Prompt", "Completion"] : [
      for harm in ["Hate", "Sexual", "Violence", "SelfHarm"] : { name = harm, source = source }
    ]
  ])

  foundry_guardrail_shields = [
    { name = "Jailbreak", source = "Prompt" },
    { name = "Indirect Attack", source = "Prompt" },
    { name = "Protected Material Text", source = "Completion" },
    { name = "Protected Material Code", source = "Completion" },
  ]
}

resource "azurerm_cognitive_account_rai_policy" "foundry_baseline" {
  name                 = local.foundry_guardrail_name
  cognitive_account_id = azurerm_cognitive_account.foundry.id
  base_policy_name     = "Microsoft.DefaultV2"
  mode                 = "Default"
  tags                 = var.tags

  dynamic "content_filter" {
    for_each = local.foundry_guardrail_harms
    content {
      name               = content_filter.value.name
      source             = content_filter.value.source
      filter_enabled     = true
      block_enabled      = true
      severity_threshold = var.foundry_guardrail_severity
    }
  }

  dynamic "content_filter" {
    for_each = local.foundry_guardrail_shields
    content {
      name           = content_filter.value.name
      source         = content_filter.value.source
      filter_enabled = true
      block_enabled  = true
    }
  }
}
