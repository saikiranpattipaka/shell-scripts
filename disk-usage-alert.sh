#!/bin/bash
# -----------------------------------------------------------------------------
# Script Name: disk-usage-alert.sh
# Description: Checks disk usage on all partitions and sends email alerts based
#              on industry-standard threshold strips.
# Author: Saikiran Pattipaka
# Date: 2023-05-17
# Version: 3.0.1
# Usage: ./disk-usage-alert.sh
# -----------------------------------------------------------------------------

set -euo pipefail

# Configuration
EMAIL="admin@gmail.com"                    # Email to send alerts to
LOGFILE="/var/log/disk_usage_monitor.log"  # Log file path
NORMAL_THRESHOLD=70                        # % usage below this is normal
WARNING_THRESHOLD=80                       # % usage above this triggers warning
CRITICAL_THRESHOLD=90                      # % usage above this triggers critical alert

# Function to print error message and exit
function error_exit {
    echo "Error: $1" >&2
    exit 1
}

# Function to send alert email
function send_alert {
    local partition=$1
    local usage=$2
    local level=$3
    local subject="Disk Usage Alert: $level on $(hostname) for partition $partition"
    local message="Partition: $partition
Usage: ${usage}%
Host: $(hostname)
Date: $(date)
Level: $level

Please take appropriate action."

    echo "$message" >> "$LOGFILE"
    echo "$message" | mail -s "$subject" "$EMAIL" || error_exit "Failed to send alert email."
}

echo "Starting disk usage check at $(date)"

# Check each mounted partition (excluding virtual filesystems)
df -hP | tail -n +2 | grep -vE 'tmpfs|udev|overlay|squashfs' | while read -r line; do
    usage=$(echo "$line" | awk '{print $5}' | sed 's/%//')
    partition=$(echo "$line" | awk '{print $6}')

    if (( usage < NORMAL_THRESHOLD )); then
        echo "$(date) - $partition usage at $usage%: NORMAL" >> "$LOGFILE"
    elif (( usage < WARNING_THRESHOLD )); then
        echo "$(date) - $partition usage at $usage%: WARNING" >> "$LOGFILE"
        send_alert "$partition" "$usage" "WARNING"
    elif (( usage < CRITICAL_THRESHOLD )); then
        echo "$(date) - $partition usage at $usage%: CRITICAL WARNING" >> "$LOGFILE"
        send_alert "$partition" "$usage" "CRITICAL WARNING"
    else
        echo "$(date) - $partition usage at $usage%: EMERGENCY" >> "$LOGFILE"
        send_alert "$partition" "$usage" "EMERGENCY"
    fi
done

echo "Disk usage check completed at $(date)"
