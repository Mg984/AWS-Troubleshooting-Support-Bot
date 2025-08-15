#!/bin/bash

# ==========================
# Technical Support Automation Bot
# ==========================

# ----- CONFIGURE THESE -----
INSTANCE_ID="i-04f11322c23ad9fc1"     
REGION="us-east-1"                    
SECURITY_GROUP_ID="sg-0e5c6e1080de774e1" # Your Security Group ID
LOG_FILE="support_bot.log"
# ---------------------------

echo "===== Technical Support Bot Started at $(date) =====" | tee -a $LOG_FILE

# Function to log and display output
log() {
    echo -e "$1" | tee -a $LOG_FILE
}

# 1️⃣ Check & install Nginx
if ! command -v nginx >/dev/null 2>&1; then
    log "[INFO] Nginx not found. Installing..."
    sudo apt update -y && sudo apt install nginx -y
    sudo systemctl start nginx
    sudo systemctl enable nginx
    log "[SUCCESS] Nginx installed and started."
else
    log "[INFO] Nginx already installed."
fi

# 2️⃣ Check if AWS CLI is installed
if ! command -v aws >/dev/null 2>&1; then
    log "[INFO] AWS CLI not found. Installing AWS CLI v2..."
    sudo apt install unzip curl -y
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
    unzip awscliv2.zip
    sudo ./aws/install
    log "[SUCCESS] AWS CLI v2 installed."
else
    log "[INFO] AWS CLI already installed."
fi

# 3️⃣ Check AWS CLI credentials
if ! aws sts get-caller-identity >/dev/null 2>&1; then
    log "[WARNING] AWS CLI credentials not set. Running 'aws configure'..."
    aws configure
fi

# 4️⃣ Check if Nginx is running
if ! systemctl is-active --quiet nginx; then
    log "[ALERT] Nginx is down. Restarting..."
    sudo systemctl restart nginx
    if systemctl is-active --quiet nginx; then
        log "[SUCCESS] Nginx restarted successfully."
    else
        log "[ERROR] Failed to restart Nginx."
    fi
else
    log "[INFO] Nginx is running."
fi

# 5️⃣ Check disk usage
DISK_USAGE=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')
log "[INFO] Disk usage is ${DISK_USAGE}%."
if [ "$DISK_USAGE" -gt 80 ]; then
    log "[WARNING] Disk usage above 80%."
fi

# 6️⃣ Reboot EC2 instance
log "[ACTION] Sending reboot command to EC2 instance $INSTANCE_ID..."
aws ec2 reboot-instances --instance-ids $INSTANCE_ID --region $REGION
log "[SUCCESS] Reboot command sent."

# 7️⃣ Check Security Group rules
log "[ACTION] Checking security group $SECURITY_GROUP_ID..."
aws ec2 describe-security-groups --group-ids $SECURITY_GROUP_ID --region $REGION | tee -a $LOG_FILE

log "===== Technical Support Bot Finished at $(date) =====" | tee -a $LOG_FILE
