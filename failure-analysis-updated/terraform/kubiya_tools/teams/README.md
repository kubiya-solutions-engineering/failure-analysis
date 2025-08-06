# Teams Communication Tools

This folder contains both Teams notification tools for the ADO build failure analysis workflow, consolidated to share common configuration and avoid duplication.

## Tools

### teams_investigation
**Purpose**: Send initial "under investigation" notification  
**Tool Definition**: `teams_investigation_tool.json`  
**Script**: `teams_investigation.py`

**Features**:
- Immediate acknowledgment that failure is being analyzed
- Simple blue-themed MessageCard with investigation status
- Team path-based routing to appropriate channels
- Support for both GitHub PR and ADO build URLs

**Arguments**:
- `team_path`: Pipeline path for routing
- `pr_title`: PR title or build name
- `pr_url`: GitHub PR or ADO build URL
- `debug`: Optional debug flag

### teams_workflow_summary
**Purpose**: Send detailed failure analysis with solutions  
**Tool Definition**: `teams_workflow_summary_tool.json`  
**Script**: `teams_workflow_summary.py`

**Features**:
- Comprehensive failure analysis and root cause identification
- Code excerpts with file paths and line numbers
- Solution recommendations and fix suggestions
- Rich red-themed MessageCard for failure notifications
- Full error details and stack trace links

**Arguments**:
- `team_path`: Pipeline path for routing
- `pr_title`, `pr_url`, `author`, `branch`: PR/Build information
- `what_failed`, `why_failed`, `quick_fix_summary`: Analysis results
- `error_details`, `stack_trace_url`, `triggered_on`: Additional context
- `code_excerpt`: Relevant code snippet with context

## Shared Configuration

### teams_channel_mapping.py
**Purpose**: Single source of truth for team routing  
**Used by**: Both tools  
**Contains**: Pipeline name → Teams webhook URL mapping

This eliminates duplication and ensures both tools use identical team routing logic.

## Workflow Integration

The tools work together to provide complete communication:

1. **teams_investigation** → "📥 We're investigating the failure..." (immediate, blue theme)
2. **teams_workflow_summary** → "🚨 Here's what failed and how to fix it" (after analysis, red theme)

## Architecture Benefits

- **Single Configuration**: One teams_channel_mapping.py file for both tools
- **Consistent Routing**: Both tools use identical team routing logic
- **Easy Maintenance**: Update team mappings in one place
- **Clean Organization**: Related functionality grouped together
- **No Duplication**: Shared dependencies and configuration

## File Structure

```
teams/
├── README.md                           # This file
├── teams_channel_mapping.py            # Shared team routing configuration
├── teams_investigation_tool.json       # Tool definition for investigation notices
├── teams_investigation.py              # Investigation notification script
├── teams_workflow_summary_tool.json    # Tool definition for detailed analysis
└── teams_workflow_summary.py           # Workflow summary script
```

This consolidated structure maintains the same functionality while improving maintainability and reducing duplication.