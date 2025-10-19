#!/bin/bash
# -----------------------------------------------------------------------------
# Script Name: ec2-inventory-report.sh
# Description: Generates a report of running EC2 instances with tags and IPs.
# Author: Saikiran Pattipaka
# Date: 2024-10-19
# Version: 2.0.3
# Usage: ./ec2-inventory-report.sh
# -----------------------------------------------------------------------------

set -euo pipefail 

# Function to print error message and exit
function error_exit {
    echo "Error: $1" >&2
    exit 1
}

# Check if AWS CLI is installed
command -v aws >/dev/null 2>&1 || error_exit "AWS CLI is not installed. Please install it and configure your credentials."

echo "Fetching EC2 inventory report for running instances..."

# Run AWS CLI command to get running EC2 instances info
aws ec2 describe-instances \
  --filters "Name=instance-state-name,Values=running" \
  --query "Reservations[*].Instances[*].[InstanceId,Tags[?Key=='Name']|[0].Value,PrivateIpAddress,InstanceType,LaunchTime]" \
  --output table || error_exit "Failed to fetch EC2 instances data."

echo "EC2 inventory report generated successfully."
