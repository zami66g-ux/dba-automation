#!/usr/bin/env bash

# Create the backup directory
mkdir -p backups || exit 1

# Generate a timestamp
stamp=$(date +%Y%m%d-%H%M%S) || exit 1

# Define the backup destination
target="backups/snapshot-$stamp"

# Create a unique backup directory
mkdir "$target" || exit 1

# Create a compressed backup archive
if tar -czf "$target/files.tar.gz" data config; then
    echo "Backup created: $target/files.tar.gz"
else
    echo "Backup failed: $target" >&2
    exit 1
fi
