#!/bin/bash

# Step 0: Set up logging
LOG_FILE="/var/log/user_script.log"
echo "Starting user creation script at $(date)" | tee -a "$LOG_FILE"

# Step 1: Check if the CSV file exists
if [ $# -ne 1 ]; then
    echo "Usage: $0 <path-to-csv-file>" | tee -a "$LOG_FILE"
    exit 1
fi

CSV_INPUT=$1

# Check if the input is a URL (remote file)
if [[ "$CSV_INPUT" == http* ]]; then
    echo "Downloading remote CSV file: $CSV_INPUT" | tee -a "$LOG_FILE"
    wget -q "$CSV_INPUT" -O /tmp/users.csv
    if [[ $? -ne 0 ]]; then
        echo "Error: Failed to download the remote CSV file." | tee -a "$LOG_FILE"
        exit 1
    fi
    CSV_FILE="/tmp/users.csv"
else
    # Check if the local file exists
    if [[ ! -f "$CSV_INPUT" ]]; then
        echo "Error: File '$CSV_INPUT' not found!" | tee -a "$LOG_FILE"
        exit 1
    fi
    CSV_FILE="$CSV_INPUT"
fi

echo "Processing CSV file: $CSV_FILE" | tee -a "$LOG_FILE"

# Step 2: Process the CSV file
while IFS=',' read -r email birthdate groups shared_folder; do
    # Skip header row
    if [[ "$email" == "e-mail" ]]; then
        continue
    fi

    # Extract username from email
    username=$(echo "$email" | cut -d'@' -f1)

    # Format password as MMYYYY
    password=$(date -d "$birthdate" +"%m%Y")

    echo "Processing user: $username" | tee -a "$LOG_FILE"

    # Step 3: Create user
    echo "Creating user: $username" | tee -a "$LOG_FILE"
    useradd -m -s /bin/bash "$username"

    # Step 4: Set default password
    echo "$username:$password" | chpasswd
    echo "Set password for $username: $password" | tee -a "$LOG_FILE"

    # Step 5: Assign secondary groups
    if [[ -n "$groups" ]]; then
        echo "Assigning secondary groups to $username: $groups" | tee -a "$LOG_FILE"
        IFS=',' read -ra group_list <<< "$groups"
        for group in "${group_list[@]}"; do
            if ! grep -q "^$group:" /etc/group; then
                groupadd "$group"
                echo "Created group: $group" | tee -a "$LOG_FILE"
            fi
            usermod -aG "$group" "$username"
        done
    fi

    # Step 6: Create shared folder if it doesn't exist
    SHARED_GROUP=$(basename "$shared_folder")
    mkdir -p "$shared_folder"
    echo "Created shared folder: $shared_folder" | tee -a "$LOG_FILE"

    # Create the group if it doesn't exist
    if ! grep -q "^$SHARED_GROUP:" /etc/group; then
        groupadd "$SHARED_GROUP"
        echo "Created group for shared folder: $SHARED_GROUP" | tee -a "$LOG_FILE"
    fi

    # Assign ownership to the shared folder
    chown root:"$SHARED_GROUP" "$shared_folder"
    chmod 770 "$shared_folder"
    echo "Set permissions for shared folder: $shared_folder" | tee -a "$LOG_FILE"

    # Step 7: Create user-specific folder in shared directory
    USER_SHARED_DIR="$shared_folder/$username"
    mkdir -p "$USER_SHARED_DIR"
    chown "$username:$username" "$USER_SHARED_DIR"
    chmod 700 "$USER_SHARED_DIR"
    echo "Created user-specific folder: $USER_SHARED_DIR" | tee -a "$LOG_FILE"

    # Step 8: Create symbolic link in user's home directory
    ln -s "$USER_SHARED_DIR" "/home/$username/shared"
    echo "Created symbolic link for $username: /home/$username/shared" | tee -a "$LOG_FILE"

done < "$CSV_FILE"

echo "User creation and environment setup completed successfully." | tee -a "$LOG_FILE"

