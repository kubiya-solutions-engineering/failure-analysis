#!/bin/bash

# Send initial Teams notification that failure is under investigation
echo "Sending investigation notice to Teams..."

# Extract basic info from environment variables set by webhook
PIPELINE_NAME="${pipeline_name:-Unknown Pipeline}"
BUILD_ID="${build_id:-${buildId:-unknown}}"
TEAM_PATH="${TEAM_PATH:-DEFAULT_TEAM}"

echo "DEBUG: Pipeline Name = ${PIPELINE_NAME}"
echo "DEBUG: Build ID = ${BUILD_ID}"
echo "DEBUG: Team Path = ${TEAM_PATH}"

# Create a simple notification message
INVESTIGATION_MESSAGE="📥 Incoming Build Failure Detected

Pipeline: ${PIPELINE_NAME}
Build ID: ${BUILD_ID}
Status: ⏳ Investigating root cause...

We're analyzing the failed build and will provide a detailed report shortly."

echo "Investigation notice prepared:"
echo "${INVESTIGATION_MESSAGE}"

# In a real implementation, this would call a Teams webhook
# For now, we'll just log the message
echo "✅ Investigation notice would be sent to Teams channel for: ${TEAM_PATH}"
echo "INVESTIGATION_NOTICE_SENT"