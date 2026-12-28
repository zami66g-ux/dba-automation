#!/usr/bin/env bash

# Create the report directory if it does not exist
mkdir -p reports

# Filter ERROR entries and save them to a report
grep -E '^[0-9-]+ [0-9:]+ ERROR ' \
logs/database.log > reports/errors.txt
