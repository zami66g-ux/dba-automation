#!/usr/bin/env bash

# Define the configuration file
config="config/database.conf"

# Create the backup directory
mkdir -p backups || exit 1

# Update the log level and create a backup
sed -i.bak 's/^log_level=.*/log_level=WARNING/' "$config" || exit 1

# Move the original configuration to the backup directory
mv "$config.bak" backups/database-before.conf || exit 1

# Display the updated setting
grep '^log_level=' "$config"
