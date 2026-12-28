#!/usr/bin/env bash

# Define the configuration file
config="config/database.conf"

# Create the backup directory
mkdir -p backups || exit 1

# Enable backup and save the original configuration
sed -i.bak 's/^backup_enabled=.*/backup_enabled=true/' "$config" || exit 1

# Move the backup file
mv "$config.bak" backups/database-before-backup.conf || exit 1

# Display the updated setting
grep '^backup_enabled=' "$config"
