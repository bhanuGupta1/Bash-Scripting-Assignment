#!/bin/bash

# Task 1: Automate User Creation and Environment Setup

# Step 1: Check if the CSV file exists
if [ $# -ne 1 ]; then
    echo "Usage: $0 <path-to-csv-file>"
    exit 1
fi

CSV_FILE=$1

if [[ ! -f "$CSV_FILE" ]]; then
    echo "Error: File '$CSV_FILE' not found!"
    exit 1
fi

# Step 2: Define shared folder base path
SHARED_FOLDER_BASE="/shared"

# Step 3: Process the CSV file
while IFS=',' read -r username fullname birthdate secondary_groups shared_folder; do
    # Skip header row
    if [[ "$username" == "username" ]]; then
        continue
    fi

    # Step 4: Create user
    useradd -m -s /bin/bash -c "$fullname" "$username"

    # Step 5: Set default password based on birthdate
    PASSWORD=$(date -d "$birthdate" +%m%Y)
    echo "$username:$PASSWORD" | chpasswd

    # Step 6: Assign secondary groups
    if [[ -n "$secondary_groups" ]]; then
        for group in $(echo "$secondary_groups" | tr ',' ' '); do
            if ! grep -q "^$group:" /etc/group; then
                groupadd "$group"
            fi
            usermod -aG "$group" "$username"
        done
    fi


    # Step 7: Create shared folder if it doesn't exist
SHARED_GROUP=$(basename "$shared_folder")
mkdir -p "$shared_folder"

# Create the group if it doesn't exist
if ! grep -q "^$SHARED_GROUP:" /etc/group; then
    groupadd "$SHARED_GROUP"
fi

# Assign ownership to the shared folder
chown root:"$SHARED_GROUP" "$shared_folder"
chmod 770 "$shared_folder"

    # Step 8: Create user-specific folder in shared directory
    USER_SHARED_DIR="$shared_folder/$username"
    mkdir -p "$USER_SHARED_DIR"
    chown "$username:$username" "$USER_SHARED_DIR"
    chmod 700 "$USER_SHARED_DIR"

    # Step 9: Create symbolic link in user's home directory
    ln -s "$USER_SHARED_DIR" "/home/$username/shared"

done < "$CSV_FILE"

echo "User creation and environment setup completed successfully."
