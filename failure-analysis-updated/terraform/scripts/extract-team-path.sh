#!/bin/bash

# Extract team-level path from ADO pipeline definition
# Takes the first 3 levels from resource.definition.path for Teams routing

echo "Extracting team path from pipeline definition..."

# Get the pipeline path from the ADO payload
# This could be in various fields like resource.definition.path, definition.path, etc.
PIPELINE_PATH="${definition_path:-${resource_definition_path:-${pipeline_path:-}}}"

echo "DEBUG: Raw pipeline path = ${PIPELINE_PATH}"

if [ -z "${PIPELINE_PATH}" ]; then
    echo "WARNING: No pipeline path found in payload"
    echo "DEFAULT_TEAM"
    exit 0
fi

# Extract first 3 levels from path like \\GBST (New)\\Corporate\\Access
# Result should be \\GBST (New)\\Corporate
TEAM_PATH=$(echo "${PIPELINE_PATH}" | sed -E 's|(\\[^\\]+\\[^\\]+\\[^\\]+).*|\1|')

# Handle case where path has fewer than 3 levels
if [ -z "${TEAM_PATH}" ] || [ "${TEAM_PATH}" = "${PIPELINE_PATH}" ]; then
    # If extraction didn't change anything or resulted in empty, use the full path
    TEAM_PATH="${PIPELINE_PATH}"
fi

echo "DEBUG: Extracted team path = ${TEAM_PATH}"
echo "${TEAM_PATH}"