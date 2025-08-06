# Webhook Outputs
output "webhook_id" {
  description = "The ID of the created Kubiya webhook"
  value       = kubiya_webhook.ado_failure_analysis.id
}

output "webhook_name" {
  description = "The name of the created Kubiya webhook"
  value       = kubiya_webhook.ado_failure_analysis.name
}

output "webhook_url" {
  description = "The URL of the Kubiya webhook endpoint"
  value       = kubiya_webhook.ado_failure_analysis.url
}

# Webhook Integration Outputs
output "webhook_integration_id" {
  description = "The ID of the webhook integration (if enabled)"
  value       = var.create_webhook_integration ? kubiya_webhook_integration.ado_build_failure[0].id : null
}

output "webhook_integration_filters" {
  description = "The filters applied to webhook integration"
  value       = var.webhook_filters
}

output "webhook_event_types" {
  description = "The event types configured for webhook"
  value       = var.webhook_event_types
}

# Service Definition Outputs
output "service_definition_id" {
  description = "The ID of the service definition (if enabled)"
  value       = var.create_service_definition ? kubiya_service_definition.failure_analysis_service[0].id : null
}

output "service_name" {
  description = "The name of the service definition"
  value       = var.service_name
}

# Configuration Outputs
output "workflow_name" {
  description = "The name of the failure analysis workflow"
  value       = "${var.region}-failure-analysis-workflow"
}

output "region" {
  description = "The deployment region"
  value       = var.region
}

output "environment" {
  description = "The deployment environment"
  value       = var.environment
}

# Team and Contact Information
output "team_name" {
  description = "The responsible team name"
  value       = var.team_name
}

output "service_contacts" {
  description = "The configured service contacts"
  value       = var.service_contacts
  sensitive   = true
}

# Analysis Configuration Outputs
output "analysis_timeout" {
  description = "The configured analysis timeout in seconds"
  value       = var.analysis_timeout
}

output "max_retries" {
  description = "The configured maximum retries"
  value       = var.max_retries
}

output "failure_severity_threshold" {
  description = "The configured failure severity threshold"
  value       = var.failure_severity_threshold
}

# Integration Configuration Outputs
output "github_integration_enabled" {
  description = "Whether GitHub integration is enabled"
  value       = var.github_integration_enabled
}

output "teams_integration_enabled" {
  description = "Whether Teams integration is enabled"
  value       = var.teams_integration_enabled
}

output "default_github_org" {
  description = "The default GitHub organization"
  value       = var.default_github_org
}

# ADO Configuration Outputs
output "ado_organization" {
  description = "The configured ADO organization"
  value       = var.ado_organization
}

output "ado_project_filter" {
  description = "The configured ADO project filters"
  value       = var.ado_project_filter
}

# Feature Flags Outputs
output "error_classification_enabled" {
  description = "Whether error classification is enabled"
  value       = var.error_classification_enabled
}

output "compatibility_matrix_enabled" {
  description = "Whether compatibility matrix checking is enabled"
  value       = var.compatibility_matrix_enabled
}

output "noise_filtering_enabled" {
  description = "Whether noise filtering is enabled"
  value       = var.noise_filtering_enabled
}

output "debug_logging_enabled" {
  description = "Whether debug logging is enabled"
  value       = var.enable_debug_logging
}

# Code Analysis Configuration Outputs
output "code_excerpt_max_lines" {
  description = "Maximum lines for code excerpts"
  value       = var.code_excerpt_max_lines
}

output "supported_file_types" {
  description = "Supported file types for analysis"
  value       = var.supported_file_types
}

output "exclude_file_patterns" {
  description = "File patterns excluded from analysis"
  value       = var.exclude_file_patterns
}

# GitHub Configuration Outputs
output "github_repository_patterns" {
  description = "GitHub repository patterns for correlation"
  value       = var.github_repository_patterns
}

output "github_branch_filters" {
  description = "Branch patterns for analysis"
  value       = var.github_branch_filters
}

# Performance Configuration Outputs
output "max_concurrent_analyses" {
  description = "Maximum concurrent failure analyses"
  value       = var.max_concurrent_analyses
}

output "teams_webhook_timeout" {
  description = "Teams webhook timeout in seconds"
  value       = var.teams_webhook_timeout
}

output "log_retention_days" {
  description = "Log retention period in days"
  value       = var.log_retention_days
}

# Security Configuration Outputs
output "secret_detection_enabled" {
  description = "Whether secret detection is enabled"
  value       = var.enable_secret_detection
}

output "sensitive_data_redaction_enabled" {
  description = "Whether sensitive data redaction is enabled"
  value       = var.redact_sensitive_data
}

# Pipeline Configuration Outputs
output "team_path_mapping" {
  description = "Custom team path mappings"
  value       = var.team_path_mapping
}

output "pipeline_exclusions" {
  description = "Pipeline patterns excluded from analysis"
  value       = var.pipeline_exclusions
}

output "critical_pipelines" {
  description = "Critical pipeline patterns"
  value       = var.critical_pipelines
}

# Deployment Information
output "deployment_region" {
  description = "The deployment region"
  value       = var.deployment_region
}

output "agent_uuid" {
  description = "The Kubiya agent UUID"
  value       = var.agent_uuid
  sensitive   = true
}