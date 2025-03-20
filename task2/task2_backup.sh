#!/bin/bash

# Task 2: Backup Script
# Author: [Bhanu]
# Date: [20 March 2025]

# Step 0: Set up logging
LOG_FILE="/var/log/user_script.log"
echo "Starting backup script at $(date)" | tee -a "$LOG_FILE"

# Step 1: Input validation
if [ $# -ne 1 ]; then
    echo "Usage: $0 <directory-to-backup>" | tee -a "$LOG_FILE"
    exit 1
fi

SOURCE_DIR=$1

# Step 2: Validate the source directory
if [[ ! -d "$SOURCE_DIR" ]]; then
    echo "Error: Directory '$SOURCE_DIR' does not exist!" | tee -a "$LOG_FILE"
    exit 1
fi

echo "Backing up directory: $SOURCE_DIR" | tee -a "$LOG_FILE"

# Step 3: Prompt for backup directory
read -p "Enter the backup directory path: " BACKUP_DIR

# Validate the backup directory
if [[ ! -d "$BACKUP_DIR" ]]; then
    echo "Error: Backup directory '$BACKUP_DIR' does not exist!" | tee -a "$LOG_FILE"
    exit 1
fi

echo "Using backup directory: $BACKUP_DIR" | tee -a "$LOG_FILE"

# Step 4: Create backup archive
TIMESTAMP=$(date +"%Y%m%d%H%M%S")
ARCHIVE_NAME="backup_$TIMESTAMP.tar.gz"
tar -czf "$ARCHIVE_NAME" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")"
if [[ $? -ne 0 ]]; then
    echo "Error: Failed to create backup archive." | tee -a "$LOG_FILE"
    exit 1
fi

echo "Created backup archive: $ARCHIVE_NAME" | tee -a "$LOG_FILE"

# Step 5: Copy to backup directory
cp "$ARCHIVE_NAME" "$BACKUP_DIR"
if [[ $? -ne 0 ]]; then
    echo "Error: Failed to copy backup archive to $BACKUP_DIR." | tee -a "$LOG_FILE"
    exit 1
fi

echo "Copied backup archive to: $BACKUP_DIR" | tee -a "$LOG_FILE"

# Step 6: Cleanup
rm -f "$ARCHIVE_NAME"
if [[ $? -ne 0 ]]; then
    echo "Warning: Failed to clean up temporary files." | tee -a "$LOG_FILE"
else
    echo "Cleaned up temporary files." | tee -a "$LOG_FILE"
fi

echo "Backup completed and stored in $BACKUP_DIR" | tee -a "$LOG_FILE"
