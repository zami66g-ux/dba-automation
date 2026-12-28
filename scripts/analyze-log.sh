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

# Create a temporary report file
tempfile=$(mktemp "$reportdir/errors.XXXXXX") || exit 1

# Open the temporary report for writing
if ! exec 3> "$tempfile"; then
    rm -f "$tempfile"
    echo "Error: Cannot write temporary report" >&2
    exit 1
fi

# Filter ERROR entries into the temporary report
grep -E '^[0-9-]+ [0-9:]+ ERROR ' "$logfile" >&3
grep_status=$?
exec 3>&-

# Check for technical errors
if [[ "$grep_status" -gt 1 ]]; then
    rm -f "$tempfile"
    echo "Error: Log analysis failed" >&2
    exit 1
fi

# Count the number of ERROR entries
if ! error_count=$(wc -l < "$tempfile"); then
    rm -f "$tempfile"
    echo "Error: Cannot count ERROR entries" >&2
    exit 1
fi

# Replace the report after successful analysis
if ! mv "$tempfile" "$reportfile"; then
    rm -f "$tempfile"
    echo "Error: Cannot save report" >&2
    exit 1
fi

# Display the result
echo "Number of errors: $error_count"
