terraform {
  required_providers {
    kubiya = {
      source = "hashicorp.com/edu/kubiya"
    }
  }
}

provider "kubiya" {}

# Kubiya Webhook with ADO Build Failure Analysis workflow
resource "kubiya_webhook" "ado_failure_analysis" {
  name   = var.webhook_name
  source = "azure_devops"
  prompt = "Analyze Azure DevOps build failure with GitHub correlation and Teams notification"
  filter = ""

  workflow = jsonencode({
    name        = "${var.region}-failure-analysis-workflow"
    description = "${title(var.region)} ADO build failure analysis with GitHub correlation and Teams integration"
    steps = [
      {
        name        = "extract-team-path"
        description = "Extract team-level path from pipeline definition for Teams routing"
        executor = {
          type = "tool"
          config = {
            tool_def = {
              name        = "extract-team-path"
              description = "Extract first 3 levels from pipeline path"
              type        = "docker"
              image       = "bash:5.1-alpine"
              with_files = [
                {
                  destination = "/tmp/extract-team-path.sh"
                  content     = file("${path.module}/scripts/extract-team-path.sh")
                }
              ]
              content = "chmod +x /tmp/extract-team-path.sh && /tmp/extract-team-path.sh"
            }
          }
        }
        output = "TEAM_PATH"
      },
      {
        name        = "send-investigation-notice"
        description = "Send initial Teams notification that failure is under investigation"
        depends     = ["extract-team-path"]
        executor = {
          type = "tool"
          config = {
            tool_def = {
              name        = "teams-investigation-notice"
              description = "Send Teams investigation notification"
              type        = "docker"
              image       = "bash:5.1-alpine"
              with_files = [
                {
                  destination = "/tmp/send-investigation.sh"
                  content     = file("${path.module}/scripts/send-investigation-notice.sh")
                }
              ]
              content = "chmod +x /tmp/send-investigation.sh && /tmp/send-investigation.sh"
            }
          }
        }
        output = "investigation_notice_status"
      },
      {
        name        = "analyze-ado-payload"
        description = "Parse ADO webhook payload and extract build failure context"
        depends     = ["send-investigation-notice"]
        executor = {
          type = "agent"
          config = {
            agent_id = var.agent_uuid
            use_cli  = true
            message  = "ANALYZE ADO BUILD FAILURE - Parse the payload and extract key information\n\nTASK: Read and understand the ADO webhook payload:\n\n```json\n$EVENT_PAYLOAD\n```\n\nEXTRACT THE FOLLOWING (use reasoning to locate fields):\n- Build pipeline name and path\n- Source branch and commit SHA\n- User who triggered the build\n- Failure timestamp\n- Failure reason from logs/messages\n- Any associated Pull Request\n- Log/diagnostic links\n\nOUTPUT FORMAT:\nPIPELINE_NAME: [name]\nCOMMIT_SHA: [sha]\nBRANCH: [branch]\nTRIGGERED_BY: [user]\nFAILURE_TIME: [timestamp]\nFAILURE_REASON: [reason]\nPR_INFO: [pr_details_if_found]\nLOG_LINKS: [diagnostic_urls]\nREPO_INFO: [github_repo_if_available]\n\nBe adaptive - field names vary across ADO payloads."
            vars = {
              event_payload = "$EVENT_PAYLOAD"
              region        = var.region
            }
          }
        }
        output = "ado_analysis_results"
      },
      {
        name        = "correlate-github-changes"
        description = "Find associated GitHub PR and analyze changed files"
        depends     = ["analyze-ado-payload"]
        executor = {
          type = "agent"
          config = {
            agent_id = var.agent_uuid
            use_cli  = true
            message  = "CORRELATE GITHUB CHANGES - Find PR and analyze changed files\n\nADO ANALYSIS RESULTS:\n$${ado_analysis_results}\n\nSTEPS TO EXECUTE:\n\n1. **SEARCH FOR PR BY COMMIT SHA**:\n   If commit SHA is available, search for PR:\n   ```bash\n   github_search --type \"prs\" --query \"[COMMIT_SHA]\" --limit \"1\"\n   ```\n\n2. **IF PR FOUND**:\n   - Get PR details: `github_pr_view --repo \"[REPO]\" --number \"[PR_NUM]\"`\n   - Get changed files: `github_pr_files --repo \"[REPO]\" --number \"[PR_NUM]\"`\n\n3. **IF NO PR FOUND**:\n   - Search for commit: `github_search --type \"commits\" --query \"repo:[REPO] sha:[SHA]\" --limit \"1\"`\n\n4. **ANALYZE CHANGED FILES**:\n   For each changed file identified:\n   ```bash\n   github_get_file --repo \"[REPO]\" --file_path \"[FILE]\" --ref \"[SHA]\"\n   ```\n\nOUTPUT:\n- PR details (title, author, URL)\n- List of actually changed files\n- Relevance of changes to the failure\n\n**CRITICAL**: Only analyze files that were ACTUALLY changed. Never guess which files to check!"
            vars = {
              github_token = var.github_token
            }
          }
        }
        output = "github_correlation_results"
      },
      {
        name        = "extract-code-context"
        description = "Extract relevant code excerpts using compatibility matrix"
        depends     = ["correlate-github-changes"]
        executor = {
          type = "tool"
          config = {
            tool_def = {
              name        = "extract-code-context"
              description = "Smart code excerpt extraction with compatibility checking"
              type        = "docker"
              image       = "bash:5.1-alpine"
              with_files = [
                {
                  destination = "/tmp/extract-code.sh"
                  content     = file("${path.module}/scripts/extract-code-context.sh")
                }
              ]
              content = "chmod +x /tmp/extract-code.sh && /tmp/extract-code.sh"
            }
          }
        }
        output = "code_excerpt_results"
      },
      {
        name        = "generate-failure-analysis"
        description = "Create comprehensive failure analysis and solution recommendations"
        depends     = ["extract-code-context"]
        executor = {
          type = "agent"
          config = {
            agent_id = var.agent_uuid
            use_cli  = true
            message  = "GENERATE FAILURE ANALYSIS - Create comprehensive failure report\n\nINPUT DATA:\nADO Analysis: $${ado_analysis_results}\nGitHub Correlation: $${github_correlation_results}\nCode Context: $${code_excerpt_results}\n\nCREATE ANALYSIS REPORT:\n\n1. **ROOT CAUSE ANALYSIS**:\n   - What specifically failed?\n   - Why did it fail?\n   - Which changes likely caused it?\n\n2. **IMPACT ASSESSMENT**:\n   - Affected services/components\n   - Deployment status\n   - User impact level\n\n3. **SOLUTION RECOMMENDATIONS**:\n   - Immediate fixes\n   - Preventive measures\n   - Testing suggestions\n\nOUTPUT FORMAT:\nWHAT_FAILED: [specific failure description]\nWHY_FAILED: [root cause explanation]\nQUICK_FIX: [immediate solution steps]\nPREVENTION: [how to avoid in future]\nCODE_ISSUE: [specific code problem if identified]\nTEST_NEEDED: [testing recommendations]\n\nBase analysis on actual evidence from the failure and code changes."
          }
        }
        output = "failure_analysis_report"
      },
      {
        name        = "send-teams-summary"
        description = "Send comprehensive failure summary to appropriate Teams channel"
        depends     = ["generate-failure-analysis"]
        executor = {
          type = "tool"
          config = {
            tool_def = merge(jsondecode(file("${path.module}/kubiya_tools/failure_analysis_reporter/tool_definition.json")), {
              with_files = [
                {
                  destination = "/tmp/send_teams_summary.py"
                  content     = file("${path.module}/kubiya_tools/failure_analysis_reporter/send_teams_summary.py")
                },
                {
                  destination = "/tmp/teams_channel_mapping.py"
                  content     = file("${path.module}/kubiya_tools/failure_analysis_reporter/teams_channel_mapping.py")
                }
              ]
            })
            args = {
              team_path           = "$${TEAM_PATH}"
              pipeline_name       = "$PIPELINE_NAME"
              commit_sha          = "$COMMIT_SHA"
              branch              = "$BRANCH"
              triggered_by        = "$TRIGGERED_BY"
              failure_time        = "$FAILURE_TIME"
              failure_reason      = "$FAILURE_REASON"
              pr_url              = "$PR_URL"
              pr_title            = "$PR_TITLE"
              pr_author           = "$PR_AUTHOR"
              what_failed         = "$${failure_analysis_report.WHAT_FAILED}"
              why_failed          = "$${failure_analysis_report.WHY_FAILED}"
              quick_fix_summary   = "$${failure_analysis_report.QUICK_FIX}"
              error_details       = "$FAILURE_REASON"
              stack_trace_url     = "$LOG_LINKS"
              code_excerpt        = "$${code_excerpt_results}"
              region              = var.region
            }
          }
        }
        output = "teams_notification_status"
      }
    ]
  })

  runner = var.kubiya_runner
}

# Optional: Create webhook integration for ADO
resource "kubiya_webhook_integration" "ado_build_failure" {
  count = var.create_webhook_integration ? 1 : 0

  webhook_id    = kubiya_webhook.ado_failure_analysis.id
  source        = "azure_devops"
  event_types   = ["build.complete"]
  
  filters = {
    result = "failed"
    status = "completed"
  }

  tags = [
    "region:${var.region}",
    "team:${var.team_name}",
    "service:failure-analysis",
    "automation:kubiya"
  ]
}

# Optional: Create service definition for tracking
resource "kubiya_service_definition" "failure_analysis_service" {
  count = var.create_service_definition ? 1 : 0
  
  service_definition = jsonencode({
    name        = var.service_name
    description = "ADO build failure analysis and Teams notification service"
    type        = "automation"
    tier        = "2"
    
    team = var.team_name
    tags = [
      "region:${var.region}",
      "service:failure-analysis",
      "automation:kubiya"
    ]
    
    integrations = {
      webhook_url = kubiya_webhook.ado_failure_analysis.url
      github      = var.github_integration_enabled
      teams       = var.teams_integration_enabled
    }
    
    contacts = var.service_contacts
  })  
}