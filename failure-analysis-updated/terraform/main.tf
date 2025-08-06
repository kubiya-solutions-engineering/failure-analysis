terraform {
  required_providers {
    kubiya = {
      source = "hashicorp.com/edu/kubiya"
    }
  }
}

provider "kubiya" {}

# Read tool definition files from consolidated teams folder
locals {
  # Shared teams channel mapping
  teams_mapping_content = base64encode(file("${path.module}/kubiya_tools/teams/teams_channel_mapping.py"))
  
  # Teams Investigation Tool
  teams_investigation_tool = replace(
    replace(
      file("${path.module}/kubiya_tools/teams/teams_investigation_tool.json"),
      "INVESTIGATION_SCRIPT_PLACEHOLDER",
      base64encode(file("${path.module}/kubiya_tools/teams/teams_investigation.py"))
    ),
    "TEAMS_MAPPING_PLACEHOLDER",
    local.teams_mapping_content
  )
  
  # Teams Workflow Summary Tool
  teams_workflow_summary_tool = replace(
    replace(
      file("${path.module}/kubiya_tools/teams/teams_workflow_summary_tool.json"),
      "WORKFLOW_SUMMARY_SCRIPT_PLACEHOLDER",
      base64encode(file("${path.module}/kubiya_tools/teams/teams_workflow_summary.py"))
    ),
    "TEAMS_MAPPING_PLACEHOLDER",
    local.teams_mapping_content
  )
}

# Kubiya Webhook with ADO Build Failure Analysis workflow
resource "kubiya_webhook" "ado_failure_analysis" {
  name   = var.webhook_name
  source = "azure_devops"
  prompt = "Analyze Azure DevOps build failure with GitHub correlation and Teams notification following webhook_prompt.txt specification"
  filter = ""

  workflow = jsonencode({
    name        = "ado-failure-analysis-workflow"
    description = "ADO build failure analysis with GitHub correlation and Teams integration"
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
        description = "Send initial Teams notification that failure is under investigation using teams_investigation tool"
        depends     = ["extract-team-path"]
        executor = {
          type = "agent"
          config = {
            agent_id = var.agent_uuid
            use_cli  = true
            message  = "SEND INVESTIGATION NOTICE - Use teams_investigation tool to send initial notification\n\nEXTRACT BUILD INFO from payload and call teams_investigation:\n\nteams_investigation \\\n  --team-path \"$${TEAM_PATH}\" \\\n  --pr-title \"Build Failure: $BUILD_NAME\" \\\n  --pr-url \"$BUILD_URL\"\n\nThis sends an immediate 'we're investigating' message to the appropriate Teams channel."
            tools = [jsondecode(local.teams_investigation_tool)]
          }
        }
        output = "investigation_notice_status"
      },
      {
        name        = "parse-ado-payload"
        description = "Step 1-2: Parse ADO webhook payload and extract build failure context"
        depends     = ["send-investigation-notice"]
        executor = {
          type = "agent"
          config = {
            agent_id = var.agent_uuid
            use_cli  = true
            message  = "## 🧠 Step 1-2: Parse ADO Payload and Determine Context\n\nAnalyze the ADO webhook payload:\n\n```json\n$EVENT_PAYLOAD\n```\n\n**EXTRACT THE FOLLOWING:**\n- Build pipeline name and path\n- Source branch and commit SHA\n- User who triggered the build\n- Failure timestamp\n- Failure reason from logs/messages\n- Any associated Pull Request info\n- Log/diagnostic links\n- GitHub repository information\n\n**DETERMINE SOURCE CODE CONTEXT:**\n- If SHA is present: Use exact SHA for GitHub correlation\n- If only branch: Note SHA unavailability and proceed with branch\n\n**OUTPUT FORMAT:**\nPIPELINE_NAME: [name]\nCOMMIT_SHA: [sha or 'unavailable']\nBRANCH: [branch]\nTRIGGERED_BY: [user]\nFAILURE_TIME: [timestamp]\nFAILURE_REASON: [reason]\nADO_BUILD_URL: [build_url]\nLOG_LINKS: [diagnostic_urls]\nREPO_INFO: [github_repo_if_available]\n\nUse reasoning to locate fields - they may be nested or have varying names."
          }
        }
        output = "ado_payload_analysis"
      },
      {
        name        = "find-github-pr"
        description = "Step 3: Identify related GitHub Pull Request using commit SHA"
        depends     = ["parse-ado-payload"]
        executor = {
          type = "agent"
          config = {
            agent_id = var.agent_uuid
            use_cli  = true
            sources = ["github-custom-secret-v2"]
            secrets = ["GH_AENETWORKS_GTO_RO"]
            message  = "## 🔍 Step 3: Find Related GitHub Pull Request\n\n**FROM PREVIOUS STEP:**\n$${ado_payload_analysis}\n\n**🎯 CRITICAL**: Search for PRs first using commit SHA - don't guess files!\n\n**IF COMMIT SHA IS AVAILABLE:**\n```bash\ngithub_search --type \"prs\" --query \"[COMMIT_SHA]\" --limit \"1\"\n```\n\n**IF PR FOUND:**\n- Get PR details: `github_pr_view --repo \"[REPO]\" --number \"[PR_NUM]\"`\n- Get changed files: `github_pr_files --repo \"[REPO]\" --number \"[PR_NUM]\"` ← **CRITICAL**\n\n**IF NO PR FOUND:**\n- Search commit: `github_search --type \"commits\" --query \"repo:[REPO] sha:[SHA]\" --limit \"1\"`\n\n**OUTPUT:**\nPR_FOUND: [yes/no]\nPR_NUMBER: [number or 'none']\nPR_TITLE: [title or build name]\nPR_AUTHOR: [author or triggerer]\nPR_URL: [GitHub PR URL or ADO build URL]\nCHANGED_FILES: [list of actually changed files]\nFILE_ANALYSIS_NEEDED: [yes/no based on files found]\n\n**Remember**: Only analyze files that were ACTUALLY changed!"
          }
        }
        output = "github_pr_analysis"
      },
      {
        name        = "analyze-changed-files"
        description = "Step 4: Analyze actual changed files from GitHub"
        depends     = ["find-github-pr"]
        executor = {
          type = "agent"
          config = {
            agent_id = var.agent_uuid
            use_cli  = true
            sources = ["github-custom-secret-v2"]
            secrets = ["GH_AENETWORKS_GTO_RO"]
            message  = "## 📄 Step 4: Analyze Changed Files\n\n**FROM PREVIOUS STEPS:**\nADO Analysis: $${ado_payload_analysis}\nGitHub PR: $${github_pr_analysis}\n\n**🚨 ONLY analyze files from CHANGED_FILES list - never guess!**\n\nFor each file in CHANGED_FILES, if FILE_ANALYSIS_NEEDED=yes:\n\n```bash\ngithub_get_file --repo \"[REPO]\" --file_path \"[FILE]\" --ref \"[SHA]\"\n```\n\n**Look for:**\n- Build pipeline configurations\n- Dependency changes\n- Configuration updates\n- Paths mentioned in error messages\n\n**OUTPUT:**\nFILES_ANALYZED: [list of files actually fetched]\nRELEVANT_CHANGES: [changes that could cause the failure]\nPIPELINE_FILES_CHANGED: [yes/no - were pipeline files modified]\nDEPENDENCY_FILES_CHANGED: [yes/no - were deps modified]\nCODE_FILES_CHANGED: [yes/no - were source files modified]\n\n**If no files to analyze:** Set FILES_ANALYZED=none and proceed."
          }
        }
        output = "changed_files_analysis"
      },
      {
        name        = "extract-code-context"
        description = "Step 5: Smart code excerpt extraction with compatibility matrix"
        depends     = ["analyze-changed-files"]
        executor = {
          type = "agent"
          config = {
            agent_id = var.agent_uuid
            use_cli  = true
            message  = "## 💻 Step 5: Extract Code Context with Compatibility Check\n\n**FROM PREVIOUS STEPS:**\nADO: $${ado_payload_analysis}\nPR: $${github_pr_analysis}\nFiles: $${changed_files_analysis}\n\n**🔍 COMPATIBILITY MATRIX CHECK:**\n\n**🚨 INCOMPATIBLE (Skip code excerpt):**\n- SonarScanner/Pipeline Errors + Source files (.cs, .js, .py, .java) → SKIP\n- NPM/Dependency Errors + Non-JS files (.cs, .py, .java) → SKIP\n\n**✅ COMPATIBLE (Extract code):**\n- SonarScanner/Pipeline Errors + Pipeline files (azure-pipelines.yml, .yml) → EXTRACT\n- NPM/Dependency Errors + JS files (package.json, .js, .ts) → EXTRACT\n- Compilation Errors + Source files → EXTRACT\n- Test Failures + Test/source files → EXTRACT\n\n**DECISION LOGIC:**\n1. Determine error type from FAILURE_REASON\n2. Check file types in FILES_ANALYZED\n3. If compatible: extract 2-5 relevant lines\n4. If incompatible: set CODE_EXCERPT=\"\" with explanation\n\n**OUTPUT:**\nERROR_TYPE: [classification]\nFILE_TYPES: [types from changed files]\nCOMPATIBILITY: [compatible/incompatible]\nCODE_EXCERPT: [relevant code with file:line format OR empty]\nEXTRACTION_REASONING: [why code was included/excluded]"
          }
        }
        output = "code_extraction_results"
      },
      {
        name        = "generate-solution"
        description = "Step 6: Generate failure analysis and solution recommendations"
        depends     = ["extract-code-context"]
        executor = {
          type = "agent"
          config = {
            agent_id = var.agent_uuid
            use_cli  = true
            message  = "## 🧩 Step 6: Generate Solution and Analysis\n\n**COMPILE ALL PREVIOUS ANALYSIS:**\nADO: $${ado_payload_analysis}\nPR: $${github_pr_analysis}\nFiles: $${changed_files_analysis}\nCode: $${code_extraction_results}\n\n**GENERATE COMPREHENSIVE ANALYSIS:**\n\n1. **Root Cause Analysis:**\n   - What specifically failed?\n   - Why did it fail?\n   - Which changes caused it?\n\n2. **Solution Recommendations:**\n   - Immediate fix steps\n   - Preventive measures\n   - Testing approach\n\n**OUTPUT STRUCTURED RESULTS:**\nWHAT_FAILED: [brief, specific description]\nWHY_FAILED: [detailed root cause explanation]\nQUICK_FIX_SUMMARY: [actionable solution steps]\nPREVENTION_TIPS: [how to avoid in future]\nTEST_RECOMMENDATIONS: [suggested testing approach]\nCONFIDENCE_LEVEL: [high/medium/low based on evidence available]\n\n**Base analysis on evidence from:**\n- Actual error messages\n- Real changed files\n- Code context (if extracted)\n- Build configuration\n\nAvoid speculation - focus on facts from the investigation."
          }
        }
        output = "solution_analysis"
      },
      {
        name        = "format-teams-variables"
        description = "Step 7-8: Format variables for Teams notification"
        depends     = ["generate-solution"]
        executor = {
          type = "agent"
          config = {
            agent_id = var.agent_uuid
            use_cli  = true
            message  = "## 📊 Step 7-8: Format Results for Teams Integration\n\n**COMPILE ALL ANALYSIS:**\nADO: $${ado_payload_analysis}\nPR: $${github_pr_analysis}\nFiles: $${changed_files_analysis}\nCode: $${code_extraction_results}\nSolution: $${solution_analysis}\n\n**FORMAT FOR TEAMS_WORKFLOW_SUMMARY TOOL:**\n\nExtract and format these variables:\n\nPR_TITLE: [from PR_TITLE or build name]\nPR_URL: [from PR_URL - GitHub PR if found, ADO build if not]\nAUTHOR: [from PR_AUTHOR or TRIGGERED_BY]\nBRANCH: [from BRANCH]\nWHAT_FAILED: [from solution_analysis.WHAT_FAILED]\nWHY_FAILED: [from solution_analysis.WHY_FAILED]\nQUICK_FIX_SUMMARY: [from solution_analysis.QUICK_FIX_SUMMARY]\nERROR_DETAILS: [from FAILURE_REASON]\nSTACK_TRACE_URL: [from LOG_LINKS]\nTRIGGERED_ON: [from FAILURE_TIME]\nCODE_EXCERPT: [from code_extraction_results.CODE_EXCERPT]\n\n**🔑 URL LOGIC VERIFICATION:**\n- If PR_FOUND=yes: Use GitHub PR URL\n- If PR_FOUND=no: Use ADO_BUILD_URL\n\n**OUTPUT FINAL FORMATTED VARIABLES:**\nAll variables ready for teams_workflow_summary tool invocation."
          }
        }
        output = "teams_formatted_variables"
      },
      {
        name        = "send-teams-summary"
        description = "Send comprehensive failure summary to appropriate Teams channel using teams_workflow_summary tool"
        depends     = ["format-teams-variables"]
        executor = {
          type = "agent"
          config = {
            agent_id = var.agent_uuid
            use_cli  = true
            sources = ["github-custom-secret-v2"]
            secrets = ["GH_AENETWORKS_GTO_RO"]
            message  = "SEND TEAMS NOTIFICATION - Use teams_workflow_summary tool to send failure analysis\n\nEXTRACT VARIABLES from teams_formatted_variables and call the tool:\n\nteams_workflow_summary \\\n  --team-path \"$${TEAM_PATH}\" \\\n  --pr-title \"$${teams_formatted_variables.PR_TITLE}\" \\\n  --pr-url \"$${teams_formatted_variables.PR_URL}\" \\\n  --author \"$${teams_formatted_variables.AUTHOR}\" \\\n  --branch \"$${teams_formatted_variables.BRANCH}\" \\\n  --what-failed \"$${teams_formatted_variables.WHAT_FAILED}\" \\\n  --why-failed \"$${teams_formatted_variables.WHY_FAILED}\" \\\n  --quick-fix-summary \"$${teams_formatted_variables.QUICK_FIX_SUMMARY}\" \\\n  --error-details \"$${teams_formatted_variables.ERROR_DETAILS}\" \\\n  --stack-trace-url \"$${teams_formatted_variables.STACK_TRACE_URL}\" \\\n  --triggered-on \"$${teams_formatted_variables.TRIGGERED_ON}\" \\\n  --code-excerpt \"$${teams_formatted_variables.CODE_EXCERPT}\"\n\nThis will automatically route to the correct Teams channel based on team path from extract-team-path step."
            tools = [jsondecode(local.teams_workflow_summary_tool)]
          }
        }
        output = "teams_notification_status"
      }
    ]
  })

  runner = var.kubiya_runner
}

