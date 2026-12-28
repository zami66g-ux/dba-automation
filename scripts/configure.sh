#!/usr/bin/env bash

# Define configuration file and desired value
config="${1:-config/database.conf}"
value="${2:-true}"

# Validate the desired value
if [[ "$value" != "true" && "$value" != "false" ]]; then
    echo "Error: Value must be true or false" >&2
    exit 1
fi

# Check if the configuration file exists and is readable
if [[ ! -f "$config" || ! -r "$config" ]]; then
    echo "Error: Cannot read config file: $config" >&2
    exit 1
fi

# Check if the configuration file is writable
if [[ ! -w "$config" ]]; then
    echo "Error: Cannot write to config file: $config" >&2
    exit 1
fi

# Count occurrences of the configuration key
key_count=$(grep -c '^backup_enabled=' "$config")
grep_status=$?

# Check for technical errors
if [[ "$grep_status" -gt 1 ]]; then
    echo "Error: Cannot search config file" >&2
    exit 1
fi

# Check that the key occurs exactly once
if [[ "$key_count" -ne 1 ]]; then
    echo "Error: backup_enabled must occur exactly once" >&2
    exit 1
fi

# Check if the desired value is already set
grep -Fxq "backup_enabled=$value" "$config"
grep_status=$?

if [[ "$grep_status" -eq 0 ]]; then
    echo "No change needed: backup_enabled=$value"
    exit 0
elif [[ "$grep_status" -gt 1 ]]; then
    echo "Error: Cannot check configuration value" >&2
    exit 1
fi

# Create the backup directory
mkdir -p backups || exit 1

# Create a unique backup file
backupfile=$(mktemp backups/database-before.XXXXXX) || exit 1

# Save the original configuration
cp -p "$config" "$backupfile" || exit 1

# Create a temporary configuration file
tempfile=$(mktemp "${config}.XXXXXX") || exit 1

# Preserve the original file permissions
cp -p "$config" "$tempfile" || {
    rm -f "$tempfile"
    exit 1
}

# Update the temporary configuration
if sed "s/^backup_enabled=.*/backup_enabled=$value/" "$config" > "$tempfile"; then
    mv "$tempfile" "$config" || {
        rm -f "$tempfile"
        exit 1
    }
else
    rm -f "$tempfile"
    echo "Error: Configuration update failed" >&2
    exit 1
fi

# Display the backup location
echo "Backup saved: $backupfile"

# Display the updated setting
grep '^backup_enabled=' "$config"
