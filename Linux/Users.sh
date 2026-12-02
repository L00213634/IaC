#!/bin/bash
# By: Ranjith
# Date: 2DEC26
# Function: Generate a monthly user login/logout report on the last day of each month
# Script: Users.sh
#
# Usage:
#   ./Users.sh          Runs only if today is the last day of the month
#   ./Users.sh --force  Forces report generation on any day (useful for testing)
#
# Recommended cron entry (run as root at 23:59 every day; script runs only on the last day):
#   59 23 * * * /path/to/Linux/Users.sh

# Resolve the directory where this script lives (/Linux)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOG_DIR="$SCRIPT_DIR/UserLogs"

# Create /Linux/UserLogs if it does not already exist
if [ ! -d "$LOG_DIR" ]
then
    mkdir -p "$LOG_DIR"
    chmod 755 "$LOG_DIR"
fi

# Check if today is the last day of the month (tomorrow's day will be 01)
# Supports GNU date (Linux: -d tomorrow) and BSD date (macOS: -v+1d)
TOMORROW=$(date -d tomorrow +%d 2>/dev/null || date -v+1d +%d 2>/dev/null)

if [ "$TOMORROW" != "01" ] && [ "$1" != "--force" ]
then
    echo "Today ($(date +"%Y-%m-%d")) is not the last day of the month. Exiting."
    echo "Tip: Run '$0 --force' to test report generation today."
    exit 0
fi

# Build the monthly report filename: monthyear.log (e.g., December2026.log)
REPORT_NAME="$(date +"%B%Y").log"
REPORT_PATH="$LOG_DIR/$REPORT_NAME"

# Do not overwrite an existing read-only report
if [ -e "$REPORT_PATH" ] && [ ! -w "$REPORT_PATH" ]
then
    echo "Report already exists and is read-only: $REPORT_PATH"
    exit 1
fi

# Generate the user login/logout report with date and time
{
    echo "============================================================"
    echo "Monthly User Login/Logout Report"
    echo "Generated on : $(date)"
    echo "Hostname     : $(hostname)"
    echo "============================================================"
    echo ""

    # Use 'last -F' on Linux for full date/time timestamps, or 'last' if -F is unsupported
    if last -F >/dev/null 2>&1
    then
        last -F
    else
        last
    fi
} > "$REPORT_PATH"

# Make the report readable by all (444) and directory non-writable by regular users (755)
# When executed by root (e.g., via root cron), regular users cannot edit or delete the report.
chmod 755 "$LOG_DIR"
chmod 444 "$REPORT_PATH"

echo "Report generated successfully: $REPORT_PATH"
ls -l "$REPORT_PATH"
exit 0
