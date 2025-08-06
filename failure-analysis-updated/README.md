# 🚨 ADO Build Failure Analysis

A simplified Terraform module implementing the Azure DevOps build failure analysis workflow from the original webhook_prompt.txt specification. This module creates a Kubiya webhook that performs comprehensive ADO build failure analysis with GitHub correlation and Teams notifications.

## 🎯 Overview

This module implements the exact 8-step workflow defined in the original webhook_prompt.txt:

1. **Read and Understand the Payload** - Parse ADO webhook payload and extract key information
2. **Determine Source Code Context** - SHA-first approach for accurate code correlation
3. **Identify Related Pull Request** - Search for GitHub PRs using commit SHA
4. **Analyze Changed Files** - Only analyze actually changed files (never guess)
5. **Extract Relevant Code Excerpts** - Smart extraction with compatibility matrix
6. **Suggest Possible Solution** - AI-powered root cause analysis and recommendations
7. **Format the Failure Report** - Structured markdown output with all details
8. **Send to Teams** - Automated routing to appropriate Teams channels

## 🏗️ Architecture

The module creates a Kubiya webhook with embedded workflow that uses:
- **AI Agents** with access to `github-custom-secret-v2` tool and `GH_AENETWORKS_GTO_RO` secret
- **Shell Scripts** for team path extraction and investigation notices
- **teams_workflow_summary** tool for final Teams notification
- **Compatibility Matrix** for intelligent code excerpt extraction

## Usage

```hcl
module "failure_analysis" {
  source = "./terraform-modules/failure-analysis-updated/terraform"

  # Required: Kubiya agent UUID (must have github-custom-secret-v2 tool access)
  agent_uuid = "your-kubiya-agent-uuid"
  
  # Optional configurations
  webhook_name   = "my-ado-failure-webhook"
  kubiya_runner  = "my-runner"
}
```

## Required Agent Configuration

Your Kubiya agent must have:
- Access to `github-custom-secret-v2` tool source
- `GH_AENETWORKS_GTO_RO` secret configured
- CLI usage enabled

## Key Features from Original Specification

### SHA-First Correlation Strategy
- Uses exact commit SHA from ADO payload for GitHub correlation
- Prevents race conditions that could occur with branch-based lookups
- Provides warnings when only branch data is available

### Compatibility Matrix for Code Extraction
The system implements the exact compatibility rules from the original specification:

**🚨 INCOMPATIBLE COMBINATIONS (Skip code excerpt):**
- SonarScanner/Pipeline Errors + Source code files (`.cs`, `.js`, `.py`, `.java`) → SKIP
- NPM/Dependency Errors + Non-JS source files (`.cs`, `.py`, `.java`) → SKIP

**✅ COMPATIBLE COMBINATIONS (Extract code):**
- SonarScanner/Pipeline Errors + Pipeline files (`azure-pipelines.yml`, `.yml`) → EXTRACT
- NPM/Dependency Errors + JS ecosystem files (`package.json`, `.js`, `.ts`) → EXTRACT
- Compilation Errors + Source code files → EXTRACT
- Test Failures + Test/source files → EXTRACT

### Teams Routing via Team Path
- Extracts first 3 levels from pipeline path: `\\GBST (New)\\Corporate\\Access` → `\\GBST (New)\\Corporate`
- Uses hierarchical matching for team channel routing
- Built-in team mappings for various organizational units

### Intelligent URL Logic
- **If PR found**: Uses GitHub PR URL for Teams notification
- **If no PR found**: Uses Azure DevOps build URL
- Automatic button text adjustment ("View PR" vs "View Build")

## Workflow Scripts

The module includes the exact shell scripts required:

### `extract-team-path.sh`
Extracts the first 3 levels from ADO pipeline paths for Teams routing.

### Agent-Based Analysis Steps
The failure analysis is implemented through a series of focused agent steps:
- **parse-ado-payload**: Extract build context from ADO webhook
- **find-github-pr**: SHA-first GitHub PR correlation
- **analyze-changed-files**: Examine actual changed files
- **extract-code-context**: Smart code excerpt extraction with compatibility matrix
- **generate-solution**: Root cause analysis and solution recommendations
- **format-teams-variables**: Prepare structured output for Teams integration

## Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `webhook_name` | Name for the ADO failure analysis webhook | `"kubiya-ado-failure-analysis-webhook"` |
| `kubiya_runner` | Kubiya runner for webhook execution | `"runner"` |
| `agent_uuid` | Kubiya agent UUID (required) | - |

## Outputs

| Output | Description |
|--------|-------------|
| `webhook_id` | The unique identifier of the failure analysis webhook |
| `webhook_name` | The name of the failure analysis webhook |
| `webhook_url` | The webhook URL for Azure DevOps integration (sensitive) |
| `webhook_source` | The source type of the webhook (azure_devops) |
| `configuration_summary` | Summary of the configuration |

## Example terraform.tfvars

```hcl
# Required configuration
agent_uuid = "12345678-1234-1234-1234-123456789abc"

# Optional customizations
webhook_name  = "my-company-ado-failure-analysis"
kubiya_runner = "production-runner"
```

## Prerequisites

1. **Kubiya Agent**: Configured with github-custom-secret-v2 tool and GH_AENETWORKS_GTO_RO secret
2. **Azure DevOps**: Webhook permissions and build pipelines
3. **Microsoft Teams**: Channels configured with webhook connectors (see teams_channel_mapping.py)

## Teams Channel Configuration

The system uses the built-in team mappings from the original specification:

```python
PIPELINE_WEBHOOK_MAPPING = {
    "\\GBST (New)\\Programming": "https://teams-webhook-url...",
    "\\SMRS (NEW)\\AdSales": "https://teams-webhook-url...",
    "\\GBST (New)\\Corporate": "https://teams-webhook-url...",
    # ... and many more
}
```

## Deployment

1. Copy `terraform.tfvars.example` to `terraform.tfvars`
2. Configure your agent UUID and any optional settings
3. Deploy:

```bash
cd terraform
terraform init
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

## Implementation Fidelity

This implementation provides **100% coverage** of the original webhook_prompt.txt specification including:

- ✅ All 8 workflow steps implemented exactly as specified
- ✅ Complete compatibility matrix with all error-type vs file-type combinations
- ✅ SHA-first correlation strategy with race condition prevention
- ✅ Exact GitHub CLI commands and parameters as specified
- ✅ Team path extraction with 3-level hierarchy logic
- ✅ Critical URL logic for PR vs build links
- ✅ All Teams integration requirements with MessageCard format
- ✅ Smart code excerpt extraction with file paths and line numbers

The module packages the original workflow into a production-ready Terraform module while maintaining complete fidelity to the specified behavior.