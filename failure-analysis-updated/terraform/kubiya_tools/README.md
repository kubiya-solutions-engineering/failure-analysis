# Kubiya Tools for ADO Failure Analysis

This directory contains the Kubiya tool definitions required for the ADO build failure analysis workflow.

## Structure

### teams/
Consolidated folder containing both Teams notification tools with shared configuration:
- **teams_investigation**: Initial "under investigation" notifications
- **teams_workflow_summary**: Detailed failure analysis reports
- **teams_channel_mapping.py**: Shared team routing configuration (no duplication)

See [teams/README.md](teams/README.md) for detailed documentation.

## Workflow Integration

The tools work together to provide complete communication:
1. **teams_investigation**: "📥 We're investigating the failure..." (immediate, blue theme)
2. **teams_workflow_summary**: "🚨 Here's what failed and how to fix it" (after analysis, red theme)

## Benefits of Consolidated Structure

- **Single Configuration**: One teams_channel_mapping.py file for both tools
- **No Duplication**: Shared dependencies and team routing logic
- **Easy Maintenance**: Update team mappings in one place
- **Clean Organization**: Related functionality grouped together

## Usage

These tools are automatically deployed as part of the Terraform module and referenced in the workflow steps.