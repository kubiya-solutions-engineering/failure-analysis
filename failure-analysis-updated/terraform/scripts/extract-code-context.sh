#!/bin/bash

# Smart code excerpt extraction with compatibility checking
# Based on the compatibility matrix from the failure analysis workflow

echo "Extracting code context with compatibility checking..."

# Get inputs from environment (set by previous workflow steps)
FAILURE_REASON="${failure_reason:-}"
CHANGED_FILES="${changed_files:-}"
ERROR_TYPE="${error_type:-}"

echo "DEBUG: Failure Reason = ${FAILURE_REASON}"
echo "DEBUG: Changed Files = ${CHANGED_FILES}"
echo "DEBUG: Error Type = ${ERROR_TYPE}"

# Function to determine error type from failure reason
determine_error_type() {
    local reason="$1"
    case "${reason,,}" in
        *sonarscanner*|*sonar*|*code*quality*)
            echo "SonarScanner"
            ;;
        *npm*|*node*|*package*)
            echo "NPM"
            ;;
        *compilation*|*compile*|*syntax*)
            echo "Compilation"
            ;;
        *test*|*assertion*)
            echo "Test"
            ;;
        *build*|*configuration*)
            echo "Build"
            ;;
        *)
            echo "Generic"
            ;;
    esac
}

# Function to get file extensions from changed files
get_file_extensions() {
    local files="$1"
    echo "${files}" | grep -oE '\.[a-zA-Z0-9]+' | sort -u | tr '\n' ' '
}

# Function to check compatibility
check_compatibility() {
    local error_type="$1"
    local file_extensions="$2"
    
    case "${error_type}" in
        "SonarScanner")
            # SonarScanner errors are compatible with pipeline files, not source code
            if echo "${file_extensions}" | grep -qE '\.yml|\.yaml|\.properties|\.xml'; then
                echo "COMPATIBLE"
            else
                echo "INCOMPATIBLE"
            fi
            ;;
        "NPM")
            # NPM errors are compatible with JS ecosystem files
            if echo "${file_extensions}" | grep -qE '\.js|\.ts|\.json'; then
                echo "COMPATIBLE"
            else
                echo "INCOMPATIBLE"
            fi
            ;;
        "Compilation"|"Test")
            # Compilation and test errors are compatible with source files
            if echo "${file_extensions}" | grep -qE '\.cs|\.js|\.py|\.java|\.go|\.ts'; then
                echo "COMPATIBLE"
            else
                echo "INCOMPATIBLE"
            fi
            ;;
        "Build")
            # Build errors are compatible with configuration files
            if echo "${file_extensions}" | grep -qE '\.yml|\.yaml|\.json|\.xml|\.properties'; then
                echo "COMPATIBLE"
            else
                echo "INCOMPATIBLE"
            fi
            ;;
        *)
            # Generic errors - assume compatible for basic analysis
            echo "COMPATIBLE"
            ;;
    esac
}

# Main logic
if [ -z "${FAILURE_REASON}" ] || [ -z "${CHANGED_FILES}" ]; then
    echo "SKIP: Insufficient data for code context extraction"
    echo ""
    exit 0
fi

# Determine error type
if [ -z "${ERROR_TYPE}" ]; then
    ERROR_TYPE=$(determine_error_type "${FAILURE_REASON}")
fi

# Get file extensions
FILE_EXTENSIONS=$(get_file_extensions "${CHANGED_FILES}")

echo "DEBUG: Determined Error Type = ${ERROR_TYPE}"
echo "DEBUG: File Extensions = ${FILE_EXTENSIONS}"

# Check compatibility
COMPATIBILITY=$(check_compatibility "${ERROR_TYPE}" "${FILE_EXTENSIONS}")

echo "DEBUG: Compatibility = ${COMPATIBILITY}"

if [ "${COMPATIBILITY}" = "INCOMPATIBLE" ]; then
    echo "INCOMPATIBLE: ${ERROR_TYPE} errors don't relate to the changed file types (${FILE_EXTENSIONS})"
    echo ""
else
    echo "COMPATIBLE: Extracting code context for ${ERROR_TYPE} error with ${FILE_EXTENSIONS} files"
    
    # In a real implementation, this would:
    # 1. Parse the changed files list
    # 2. Extract relevant code sections based on the error
    # 3. Format the code excerpt with file paths and line numbers
    
    # For demonstration, create a mock code excerpt
    if echo "${CHANGED_FILES}" | grep -q "package.json"; then
        echo "📁 package.json:15
\"scripts\": {
  \"build\": \"ng build --output-path=dist/ui\",  ← Should be AccountAndFinance/ui/dist/ui
  \"test\": \"ng test\"
}"
    elif echo "${CHANGED_FILES}" | grep -q "azure-pipelines.yml"; then
        echo "📁 azure-pipelines.yml:47
- task: CopyFiles@2
  inputs:
    sourceFolder: '/home/vsts/work/1/s/AccountAndFinance/ui/dist/ui'  ← Missing folder
    targetFolder: '\$(Build.ArtifactStagingDirectory)'"
    else
        echo "📁 ${CHANGED_FILES%%,*}:1
# Code excerpt would be extracted here based on error analysis
# Error type: ${ERROR_TYPE}
# This section likely contains the issue"
    fi
fi