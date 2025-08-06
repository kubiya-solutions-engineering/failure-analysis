# 🚨 ADO Build Failure Analysis

An AI-powered Azure DevOps build failure analysis automation system that transforms failed builds into comprehensive investigations with GitHub correlation and actionable Microsoft Teams notifications.

## 🎯 Overview

The ADO Build Failure Analysis module provides:
- Real-time automated build failure investigation using AI agents
- Intelligent GitHub PR/commit correlation and code analysis
- Smart code context extraction with compatibility matrix
- Comprehensive Teams notifications with interactive response options
- Multi-region deployment support with hierarchical team routing

## 🏗️ Architecture

```mermaid
flowchart TB
    %% External Systems
    ADO["🔧 Azure DevOps"]
    GITHUB["🐙 GitHub"]
    TEAMS["💬 Microsoft Teams"]
    
    %% Core Components
    WEBHOOK["📡 Kubiya Webhook"]
    AGENTS["🤖 AI Analysis Agents"]
    WORKFLOW["⚙️ 7-Step Workflow"]
    
    %% Analysis Tools
    PAYLOAD["🔍 Payload Parser"]
    CORRELATOR["🔗 GitHub Correlator"]
    CONTEXT["💻 Code Context Extractor"]
    COMPAT["🧩 Compatibility Matrix"]
    
    %% Output Components
    ANALYSIS["📋 Failure Analysis"]
    SUMMARY["📈 Teams Summary"]
    ROUTING["🎯 Team Routing"]

    %% Flow Connections
    ADO -->|"Build Failed Event"| WEBHOOK
    WEBHOOK -->|"Activates"| WORKFLOW
    WORKFLOW -->|"Deploys"| AGENTS
    
    AGENTS -->|"Parses"| PAYLOAD
    AGENTS -->|"Correlates"| CORRELATOR
    CORRELATOR -->|"Analyzes"| GITHUB
    
    AGENTS -->|"Uses"| CONTEXT
    CONTEXT -->|"Checks"| COMPAT
    
    AGENTS -->|"Generates"| ANALYSIS
    ANALYSIS -->|"Creates"| SUMMARY
    SUMMARY -->|"Routes via"| ROUTING
    ROUTING -->|"Notifies"| TEAMS

    %% Styling
    classDef external fill:#e3f2fd,stroke:#1976d2,stroke-width:2px,color:black
    classDef core fill:#f1f8e9,stroke:#388e3c,stroke-width:2px,color:black  
    classDef analysis fill:#fff3e0,stroke:#f57c00,stroke-width:2px,color:black
    classDef output fill:#fce4ec,stroke:#c2185b,stroke-width:2px,color:black
    
    class ADO,GITHUB,TEAMS external
    class WEBHOOK,AGENTS,WORKFLOW core
    class PAYLOAD,CORRELATOR,CONTEXT,COMPAT analysis
    class ANALYSIS,SUMMARY,ROUTING output
```

## Usage

```hcl
module "failure_analysis" {
  source = "./terraform-modules/failure-analysis-updated/terraform"

  # Required variables
  kubiya_api_key = var.kubiya_api_key
  github_token   = var.github_token
  agent_uuid     = "your-kubiya-agent-uuid"
  region         = "na"  # or "eu", "us"

  # Integration configuration
  teams_integration_enabled  = true
  github_integration_enabled = true
  
  # ADO configuration
  ado_organization = "your-ado-org"
  
  # Optional: Team routing
  team_path_mapping = {
    "\\Custom\\Team\\Path" = "https://your-teams-webhook-url.com"
  }
}
```

## Intelligent Workflow (7 Steps)

### 1. **Team Path Extraction** 
- Parses ADO pipeline definition to extract team-level path
- Uses first 3 levels for Teams channel routing
- Example: `\\GBST (New)\\Corporate\\Access` → `\\GBST (New)\\Corporate`

### 2. **Investigation Notice**
- Sends immediate Teams notification that analysis is starting
- Provides build ID and pipeline information
- Sets expectation for detailed report to follow

### 3. **ADO Payload Analysis** (AI Agent)
- Intelligent parsing of ADO webhook payload
- Extracts: pipeline name, commit SHA, branch, user, timestamp, failure reason
- Adapts to varying ADO payload structures using reasoning

### 4. **GitHub Correlation** (AI Agent)
- **SHA-First Approach**: Uses exact commit SHA for correlation (prevents race conditions)
- Searches for associated GitHub PR or direct commit
- Identifies actual changed files (never guesses)
- Extracts PR details: title, author, description, file changes

### 5. **Code Context Extraction**
- **Compatibility Matrix**: Ensures error-type matches file-type for relevance
- **INCOMPATIBLE**: SonarScanner errors + C# source files → Skip extraction
- **COMPATIBLE**: NPM errors + package.json → Extract code context
- Smart code snippet extraction with file paths and line numbers

### 6. **Failure Analysis Generation** (AI Agent)
- Comprehensive root cause analysis
- Impact assessment and solution recommendations
- Immediate fixes and preventive measures
- Testing suggestions based on failure type

### 7. **Teams Summary Delivery**
- Routes to appropriate Teams channel based on team path
- Rich MessageCard format with interactive buttons
- Includes: failure details, code context, PR links, action buttons
- Color-coded (red for failures) with structured facts display

## Error-Type Compatibility Matrix

The system uses intelligent compatibility checking to prevent irrelevant code analysis:

| Error Type | Compatible Files | Action |
|------------|------------------|---------|
| SonarScanner | `.yml`, `.yaml`, `.properties` | Extract pipeline config |
| NPM/Node | `.js`, `.ts`, `.json`, `package.json` | Extract dependencies |
| Compilation | `.cs`, `.js`, `.py`, `.java`, `.go` | Extract source code |
| Test Failures | Test files + source files | Extract test/source code |
| Build Config | `.yml`, `.yaml`, `.json`, `.xml` | Extract configuration |

**Example Compatibility Check**:
```
Error: "A pull request analysis cannot have the branch analysis parameter 'sonar.branch.name'"
Changed Files: ["source/App.Tests/Constants.cs", "source/App/Service.cs"]  
Compatibility: INCOMPATIBLE ❌
Action: Skip code excerpt - SonarScanner config issue unrelated to C# source
```

## Teams Integration

### Hierarchical Team Routing

The system automatically routes notifications to the correct Teams channels based on ADO pipeline paths:

```python
PIPELINE_WEBHOOK_MAPPING = {
    "\\GBST (New)\\Programming": "https://teams-webhook-url-1",
    "\\SMRS (NEW)\\AdSales": "https://teams-webhook-url-2", 
    "\\GBST (New)\\Corporate": "https://teams-webhook-url-3",
    # ... additional team mappings
}
```

### Teams Message Features

- **Rich MessageCards**: Color-coded failure notifications (red theme)
- **Structured Facts**: Pipeline, author, branch, error details, fix suggestions
- **Code Context**: Formatted code blocks with file paths
- **Interactive Buttons**: Direct links to GitHub PRs and build logs
- **Timestamp Formatting**: Human-readable failure times

## Key Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `kubiya_api_key` | Kubiya API key | Required |
| `github_token` | GitHub personal access token | Required |
| `agent_uuid` | Kubiya agent UUID | Required |
| `region` | Deployment region (na, eu, us) | Required |
| `teams_integration_enabled` | Enable Teams notifications | `true` |
| `github_integration_enabled` | Enable GitHub correlation | `true` |
| `compatibility_matrix_enabled` | Enable smart code extraction | `true` |
| `analysis_timeout` | Analysis timeout (seconds) | `900` |
| `code_excerpt_max_lines` | Max lines for code excerpts | `10` |

## Advanced Configuration

### Enterprise Setup
```hcl
module "failure_analysis" {
  source = "./terraform-modules/failure-analysis-updated/terraform"
  
  # Core configuration
  kubiya_api_key = var.kubiya_api_key
  github_token   = var.github_token
  agent_uuid     = var.agent_uuid
  region         = "na"
  
  # Advanced features
  compatibility_matrix_enabled = true
  error_classification_enabled = true
  noise_filtering_enabled      = true
  
  # Custom team routing
  team_path_mapping = {
    "\\Custom\\Team\\Path" = "https://your-teams-webhook.com"
  }
  
  # Pipeline filtering
  pipeline_exclusions = ["*test*", "*sandbox*"] 
  critical_pipelines  = ["*production*", "*release*"]
  
  # Performance tuning
  analysis_timeout         = 600
  max_concurrent_analyses  = 3
  code_excerpt_max_lines   = 8
}
```

### Multi-Region Deployment
```hcl
module "failure_analysis_na" {
  source = "./terraform-modules/failure-analysis-updated/terraform"
  region = "na"
  # ... configuration
}

module "failure_analysis_eu" {
  source = "./terraform-modules/failure-analysis-updated/terraform"
  region = "eu"
  # ... configuration
}
```

## Outputs

| Output | Description |
|--------|-------------|
| `webhook_id` | ADO failure analysis webhook ID |
| `webhook_url` | Kubiya webhook endpoint URL |
| `webhook_integration_id` | ADO integration configuration ID |
| `service_definition_id` | Service catalog entry ID |

## Prerequisites

1. **Azure DevOps**: Organization with webhook permissions and build pipelines
2. **Kubiya Account**: API key and configured agent with GitHub access
3. **GitHub Integration**: Personal access token with repository read permissions
4. **Microsoft Teams**: Workspace with webhook connector configuration

## Example terraform.tfvars

```hcl
# Core Configuration
kubiya_api_key = "your-kubiya-api-key"
github_token   = "your-github-token"
agent_uuid     = "your-agent-uuid"

# Deployment Configuration  
region      = "na"
environment = "prod"

# ADO Configuration
ado_organization = "your-ado-org"

# Integration Settings
teams_integration_enabled  = true
github_integration_enabled = true

# Team Configuration
team_name = "devops"
service_contacts = [
  {
    name    = "DevOps Team"
    type    = "teams"
    contact = "#devops-alerts"
  }
]
```

## Intelligence Features

### 1. **Race Condition Prevention**
- **SHA-First Correlation**: Always uses exact commit SHA from ADO payload
- **Branch Warning**: Alerts when only branch data is available
- **Temporal Consistency**: Ensures analysis matches the actual failed build state

### 2. **Smart Code Analysis**
- **Compatibility Checking**: Prevents analyzing irrelevant code changes
- **Context Focus**: Emphasizes actionable error-related information  
- **Noise Filtering**: Removes build noise and focuses on actual issues

### 3. **Hierarchical Team Routing**
- **Path-Based Routing**: Extracts team paths from ADO pipeline definitions
- **Partial Matching**: Handles nested team structures intelligently
- **Fallback Mechanisms**: Default routing for unmapped pipelines

### 4. **Multi-Platform Integration**
- **ADO ↔ GitHub**: Seamless build-to-code correlation
- **GitHub ↔ Teams**: PR links and code context in notifications
- **Intelligent Fallbacks**: Graceful degradation when platforms unavailable

## Troubleshooting

### Common Issues

1. **Webhook Not Triggering**: Check ADO webhook configuration and event filters
2. **GitHub Correlation Failing**: Verify GitHub token permissions and repository access
3. **Teams Notifications Missing**: Check team path mapping and webhook URLs
4. **Code Context Extraction Issues**: Enable debug logging and verify compatibility matrix
5. **Agent Timeouts**: Increase analysis timeout or check agent resources

### Debug Mode

Enable debug logging for detailed troubleshooting:
```hcl
enable_debug_logging = true
```

## Security Features

- **Token Security**: All API keys marked as sensitive variables
- **Secret Detection**: Automatic detection and redaction of secrets in code excerpts
- **Data Sanitization**: Removal of sensitive information from failure reports
- **Access Control**: Team-based webhook routing and permissions

## Performance Optimizations

- **Concurrent Analysis**: Configurable concurrent failure analysis limit
- **Timeout Management**: Configurable analysis timeouts with fallbacks
- **Log Retention**: Configurable retention for analysis logs
- **Resource Limits**: Code excerpt size limits to prevent Teams message overload

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes with proper testing
4. Update documentation as needed
5. Submit a pull request

## License

This module is licensed under the MIT License. See LICENSE file for details.