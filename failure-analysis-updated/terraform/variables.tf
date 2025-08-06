# Core Webhook Configuration
variable "webhook_name" {
  description = "Name for the ADO failure analysis webhook"
  type        = string
  default     = "kubiya-ado-failure-analysis-webhook"
}

variable "region" {
  description = "Deployment region (na, eu, us, etc.)"
  type        = string
  validation {
    condition     = can(regex("^[a-z]{2,3}$", var.region))
    error_message = "Region must be 2-3 lowercase letters (e.g., na, eu, us)."
  }
}

variable "kubiya_runner" {
  description = "Kubiya runner for webhook execution"
  type        = string
  default     = "runner"
}

variable "kubiya_api_key" {
  description = "Kubiya API key for authentication (UserKey token). Can be set via KUBIYA_API_KEY environment variable."
  type        = string
  sensitive   = true
  default     = null

  validation {
    condition     = var.kubiya_api_key != null && var.kubiya_api_key != ""
    error_message = "Kubiya API key is required. Set it via the kubiya_api_key variable or KUBIYA_API_KEY environment variable."
  }
}

# GitHub Integration Configuration
variable "github_token" {
  description = "GitHub personal access token for API access"
  type        = string
  sensitive   = true
  default     = null
}

variable "github_integration_enabled" {
  description = "Whether to enable GitHub integration for PR correlation"
  type        = bool
  default     = true
}

variable "default_github_org" {
  description = "Default GitHub organization for repository correlation"
  type        = string
  default     = ""
}

# Teams Integration Configuration
variable "teams_integration_enabled" {
  description = "Whether to enable Microsoft Teams notifications"
  type        = bool
  default     = true
}

variable "default_teams_channel" {
  description = "Default Teams channel for unmapped pipelines"
  type        = string
  default     = ""
}

variable "teams_webhook_timeout" {
  description = "Timeout for Teams webhook calls in seconds"
  type        = number
  default     = 30
}

# Agent Configuration
variable "agent_uuid" {
  description = "Kubiya agent UUID for failure analysis"
  type        = string
}

# Failure Analysis Configuration
variable "analysis_timeout" {
  description = "Timeout for failure analysis in seconds"
  type        = number
  default     = 900
}

variable "max_retries" {
  description = "Maximum retries for analysis steps"
  type        = number
  default     = 3
}

variable "code_excerpt_max_lines" {
  description = "Maximum lines to extract for code excerpts"
  type        = number
  default     = 10
}

variable "enable_debug_logging" {
  description = "Enable debug logging for troubleshooting"
  type        = bool
  default     = false
}

# ADO Integration Configuration
variable "ado_organization" {
  description = "Azure DevOps organization name"
  type        = string
  default     = ""
}

variable "ado_project_filter" {
  description = "Filter for specific ADO projects (empty for all)"
  type        = list(string)
  default     = []
}

variable "failure_severity_threshold" {
  description = "Minimum failure severity to trigger analysis (low, medium, high, critical)"
  type        = string
  default     = "medium"
  validation {
    condition     = contains(["low", "medium", "high", "critical"], var.failure_severity_threshold)
    error_message = "Failure severity threshold must be one of: low, medium, high, critical."
  }
}

# Workflow Configuration
variable "workflow_name" {
  description = "Name of the failure analysis workflow"
  type        = string
  default     = "ado-failure-analysis-workflow"
}

variable "workflow_description" {
  description = "Description of the failure analysis workflow"
  type        = string
  default     = "ADO build failure analysis with GitHub correlation and Teams integration"
}

# Service Definition Configuration
variable "create_service_definition" {
  description = "Whether to create a service definition"
  type        = bool
  default     = true
}

variable "service_name" {
  description = "Name for the service definition"
  type        = string
  default     = "kubiya-failure-analysis"
}

variable "team_name" {
  description = "Team responsible for the failure analysis service"
  type        = string
  default     = "devops"
}

variable "service_contacts" {
  description = "Service contacts for failure analysis"
  type = list(object({
    name    = string
    type    = string
    contact = string
  }))
  default = [
    {
      name    = "DevOps Team"
      type    = "teams"
      contact = "#devops-alerts"
    },
    {
      name    = "On-Call Engineer"
      type    = "email"
      contact = "oncall@example.com"
    }
  ]
}

# Webhook Integration Configuration
variable "create_webhook_integration" {
  description = "Whether to create ADO webhook integration"
  type        = bool
  default     = true
}

variable "webhook_event_types" {
  description = "ADO event types to trigger webhook"
  type        = list(string)
  default     = ["build.complete"]
}

variable "webhook_filters" {
  description = "Filters for ADO webhook events"
  type        = map(string)
  default = {
    result = "failed"
    status = "completed"
  }
}

# Error Handling Configuration
variable "error_classification_enabled" {
  description = "Enable intelligent error classification"
  type        = bool
  default     = true
}

variable "compatibility_matrix_enabled" {
  description = "Enable error-type vs file-type compatibility checking"
  type        = bool
  default     = true
}

variable "noise_filtering_enabled" {
  description = "Enable noise filtering in log analysis"
  type        = bool
  default     = true
}

# Pipeline Routing Configuration
variable "team_path_mapping" {
  description = "Custom team path to Teams channel mapping"
  type        = map(string)
  default     = {}
}

variable "pipeline_exclusions" {
  description = "Pipeline patterns to exclude from analysis"
  type        = list(string)
  default     = []
}

variable "critical_pipelines" {
  description = "Pipeline patterns that require immediate escalation"
  type        = list(string)
  default     = []
}

# Environment Configuration
variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "prod"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "deployment_region" {
  description = "Deployment region for multi-region setups"
  type        = string
  default     = "us-east-1"
}

# GitHub Repository Discovery
variable "github_repository_patterns" {
  description = "Patterns to match GitHub repositories for correlation"
  type        = list(string)
  default     = ["*"]
}

variable "github_branch_filters" {
  description = "Branch patterns to analyze (empty for all branches)"
  type        = list(string)
  default     = ["main", "master", "develop", "release/*", "hotfix/*"]
}

# Code Analysis Configuration
variable "supported_file_types" {
  description = "File types to analyze for code excerpts"
  type        = list(string)
  default     = [".yml", ".yaml", ".json", ".js", ".ts", ".cs", ".py", ".java", ".go", ".tf"]
}

variable "exclude_file_patterns" {
  description = "File patterns to exclude from analysis"
  type        = list(string)
  default     = ["node_modules/*", "*.min.js", "*.map", "vendor/*", ".git/*"]
}

# Performance Configuration
variable "max_concurrent_analyses" {
  description = "Maximum concurrent failure analyses"
  type        = number
  default     = 5
}

variable "log_retention_days" {
  description = "Days to retain analysis logs"
  type        = number
  default     = 30
}

# Security Configuration
variable "enable_secret_detection" {
  description = "Enable detection of secrets in code excerpts"
  type        = bool
  default     = true
}

variable "redact_sensitive_data" {
  description = "Redact sensitive data from failure reports"
  type        = bool
  default     = true
}

# Additional Configuration
variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}