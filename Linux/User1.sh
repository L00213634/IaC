#                             Online Bash Shell.
#                 Code, Compile, Run and Debug Bash script online.
# Write your code in this editor and press "Run" button to execute it.


#!/bin/bash

# ---------------------------------------------------------
# Script Name: Users.sh
# Location: /Linux/Users.sh
# Purpose: Generate a monthly report of user login/logout
#          activity on the last day of each month.
# Author: Student
# Date: December 2026
# ---------------------------------------------------------

# Directory where monthly reports will be stored
LOG_DIR="/Linux/UserLogs"

# Create the UserLogs directory if it does not exist
mkdir -p "$LOG_DIR"



# Get today's date
TODAY=$(date +%d)

# Get the last day of the current month
LAST_DAY=$(date -d "$(date +%Y-%m-01) +1 month -1 day" +%d)

# Check whether today is the last day of the month
if [ "$TODAY" -eq "$LAST_DAY" ]; then

    # Get the current month and year
    MONTH_YEAR=$(date +%B%Y)

    # Set the report filename
    REPORT="$LOG_DIR/${MONTH_YEAR}.log"

    # Generate the login/logout report
    {
        echo "=========================================="
        echo "       MONTHLY USER LOGIN/LOGOUT REPORT"
        echo "=========================================="
        echo "Month: $(date +%B %Y)"
        echo "Report generated: $(date)"
        echo "=========================================="
        echo ""
        echo "USER LOGIN AND LOGOUT DETAILS"
        echo "------------------------------------------"

        # Retrieve login/logout information
        last -F

        echo ""
        echo "=========================================="
        echo "End of monthly report"
    } > "$REPORT"

    # Set permissions:
    # Owner (root): read/write
    # Group: read only
    # Others: read only
    chmod 644 "$REPORT"

    # Ensure root owns the report
    chown root:root "$REPORT"

    echo "Monthly report successfully created: $REPORT"

else
    echo "Today is not the last day of the month."
    echo "No monthly report generated."
fi

exit 0
