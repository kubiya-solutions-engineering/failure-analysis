# Core Webhook Outputs
output "webhook_id" {
  description = "The unique identifier of the failure analysis webhook"
  value       = kubiya_webhook.ado_failure_analysis.id
}

output "webhook_name" {
  description = "The name of the failure analysis webhook"
  value       = kubiya_webhook.ado_failure_analysis.name
}

output "webhook_url" {
  description = "The webhook URL for Azure DevOps integration"
  value       = kubiya_webhook.ado_failure_analysis.url
  sensitive   = true
}

output "webhook_source" {
  description = "The source type of the webhook (azure_devops)"
  value       = kubiya_webhook.ado_failure_analysis.source
}

# Configuration Summary
output "configuration_summary" {
  description = "Summary of the failure analysis configuration"
  value = {
    webhook_name = kubiya_webhook.ado_failure_analysis.name
    agent_uuid   = var.agent_uuid
  }
}