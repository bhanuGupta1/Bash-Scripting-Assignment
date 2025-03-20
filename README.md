# Bash Scripting Assignment

## Author
- Name: Bhanu Gupta
- Student ID: 1000124562
- Last Updated: 20 March 2025

## Overview
This project has two tasks:
1. **Task 1**: Automate user creation and environment setup in a Dockerized Ubuntu container.
2. **Task 2**: Create a backup script to compress directories.

## Setup Instructions
### Prerequisites
- Install Docker:
  ```bash
  sudo apt update && sudo apt install -y docker.io
  sudo systemctl start docker && sudo systemctl enable docker
  ```
- Pull Ubuntu image:
  ```bash
  docker pull ubuntu:latest
  ```
- Run container:
  ```bash
  docker run -it --name assignmentOS -v $(pwd):/project ubuntu:latest bash
  ```
- Inside container, install tools:
  ```bash
  apt-get update && apt-get install -y sudo nano wget curl git zip
  ```

## How to Execute Scripts
### Task 1: User Creation
```bash
cd /project/Bash-Scripting-Assignment/task1
./task1_user_creation.sh /project/Bash-Scripting-Assignment/task1/users.csv
```
Check users and groups:
```bash
cat /etc/passwd
cat /etc/group
```

### Task 2: Backup Script
```bash
cd /project/Bash-Scripting-Assignment/task2
./task2_backup.sh /test_directory
```
Verify backup:
```bash
ls -l /local_backups
```

## Project Structure
```
/project/
├── Bash-Scripting-Assignment/
│   ├── README.md
│   ├── task1/
│   │   ├── users.csv
│   │   └── task1_user_creation.sh
│   └── task2/
│       └── task2_backup.sh
```

## Troubleshooting
- **File not found**: Ensure correct file path.
- **Permission Denied**: Use `sudo`.
- **Logs not created**:
  ```bash
  sudo mkdir -p /var/log && sudo chmod 777 /var/log
  ```
- **Docker not running**:
  ```bash
  docker start assignmentOS && docker exec -it assignmentOS bash
  ```
