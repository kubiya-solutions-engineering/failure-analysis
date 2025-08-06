# Core Webhook Configuration
variable "webhook_name" {
  description = "Name for the ADO failure analysis webhook"
  type        = string
  default     = "kubiya-ado-failure-analysis-webhook"
}

variable "kubiya_runner" {
  description = "Kubiya runner for webhook execution"
  type        = string
  default     = "runner"
}

# Agent Configuration
variable "agent_uuid" {
  description = "Kubiya agent UUID for failure analysis (must have access to github-custom-secret-v2 tool and GH_AENETWORKS_GTO_RO secret)"
  type        = string
}