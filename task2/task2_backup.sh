#!/bin/bash

# Task 2: Backup Script
# Author: [Bhanu]
# Date: [20 March 2025]

# Step 1: Input validation
if [ $# -ne 1 ]; then
    echo "Usage: $0 <directory-to-backup>"
    exit 1
fi

SOURCE_DIR=$1
BACKUP_DIR="/local_backups"

# Step 2: Validate the source directory
if [[ ! -d "$SOURCE_DIR" ]]; then
    echo "Error: Directory '$SOURCE_DIR' does not exist!"
    exit 1
fi

# Step 3: Create backup archive
TIMESTAMP=$(date +"%Y%m%d%H%M%S")
ARCHIVE_NAME="backup_$TIMESTAMP.tar.gz"
tar -czf "$ARCHIVE_NAME" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")"

# Step 4: Copy to local backup directory
cp "$ARCHIVE_NAME" "$BACKUP_DIR"

# Step 5: Cleanup
rm -f "$ARCHIVE_NAME"

echo "Backup completed and stored in $BACKUP_DIR"
