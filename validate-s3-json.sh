#!/bin/bash
# -----------------------------------------------------------------------------
# Script Name: validate-s3-json.sh
# Description: Validate JSON files stored in an S3 bucket prefix using jq.
# Author: Saikiran Pattipaka
# Date: 2024-03-15
# Version: 6.0.1
# Usage: ./validate-s3-json.sh [bucket] [prefix]
# Default bucket and prefix based on date if not provided.
# -----------------------------------------------------------------------------

set -euo pipefail

# Default values - override by command line args if given
BUCKET="${1:-competitor-data-bucket}"
PREFIX="${2:-raw/$(date +%F)/}"

# Function to print error and exit
function error_exit {
    echo "Error: $1" >&2
    exit 1
}

# Check required commands are available
for cmd in aws jq; do
    command -v "$cmd" >/dev/null 2>&1 || error_exit "'$cmd' is not installed or not in PATH."
done

echo "Validating JSON files in s3://$BUCKET/$PREFIX"

# List files under the prefix
FILES=$(aws s3 ls "s3://$BUCKET/$PREFIX" | awk '{print $4}') || error_exit "Failed to list files in s3://$BUCKET/$PREFIX"

if [[ -z "$FILES" ]]; then
    echo "No files found at s3://$BUCKET/$PREFIX"
    exit 0
fi

# Loop through each file
for file in $FILES; do
    echo -n "Checking $file ... "
    # Download and validate JSON content with jq
    if aws s3 cp "s3://$BUCKET/$PREFIX$file" - 2>/dev/null | jq empty >/dev/null 2>&1; then
        echo "✅ Valid JSON"
    else
        echo "❌ Invalid JSON"
    fi
done

echo "Validation complete."
