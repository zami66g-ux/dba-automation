#!/usr/bin/env bash

# Define file and directory paths
logfile="${1:-logs/database.log}"
reportdir="reports"
reportfile="$reportdir/errors.txt"

# Check if the log file exists and is readable
if [[ ! -f "$logfile" || ! -r "$logfile" ]]; then
    echo "Error: Cannot read log file: $logfile" >&2
    exit 1
fi

# Create the report directory if it does not exist
if ! mkdir -p "$reportdir"; then
    echo "Error: Cannot create report directory" >&2
    exit 1
fi

# Filter ERROR entries and save them to a report
grep -E '^[0-9-]+ [0-9:]+ ERROR ' \
"$logfile" > "$reportfile"

# Check the exit status of grep
grep_status=$?

if [[ "$grep_status" -gt 1 ]]; then
    echo "Error: Log analysis failed" >&2
    exit 1
fi

# Count the number of ERROR entries
error_count=$(wc -l < "$reportfile")

# Display the result
echo "Number of errors: $error_count"
