#!/bin/bash
# ===============================================================
# Author: Ramu Prajapati
# Description: Server Resource Monitoring Script with Email Alerts
# ===============================================================

# ------------------ Configuration ------------------
TO_EMAIL="ramuprajapati102001@gmail.com"       # Receiver email
EMAIL_SUBJECT="[ALERT] Resource Usage Exceeded Threshold!"

# Threshold values (in percentage)
CPU_THRESHOLD=80
MEM_THRESHOLD=85
DISK_THRESHOLD=90

# Log file
LOG_FILE="/home/ramu/resource_monitor.log"

# Date and hostname
DATE=$(date "+%Y-%m-%d %H:%M:%S")
HOSTNAME=$(hostname)

# ------------------ Functions ------------------

check_cpu_usage() {
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}' | awk -F. '{print $1}')
    echo "$DATE | CPU Usage: ${CPU_USAGE}%" >> "$LOG_FILE"

    if [ "$CPU_USAGE" -gt "$CPU_THRESHOLD" ]; then
        ALERT_MESSAGE="CPU usage is high: ${CPU_USAGE}% (Threshold: ${CPU_THRESHOLD}%)"
        echo "$ALERT_MESSAGE"
        send_email_alert "$ALERT_MESSAGE"
    fi
}

check_memory_usage() {
    MEM_USAGE=$(free | awk '/Mem/{printf("%.0f"), $3/$2*100}')
    echo "$DATE | Memory Usage: ${MEM_USAGE}%" >> "$LOG_FILE"

    if [ "$MEM_USAGE" -gt "$MEM_THRESHOLD" ]; then
        ALERT_MESSAGE="Memory usage is high: ${MEM_USAGE}% (Threshold: ${MEM_THRESHOLD}%)"
        echo "$ALERT_MESSAGE"
        send_email_alert "$ALERT_MESSAGE"
    fi
}

check_disk_usage() {
    DISK_USAGE=$(df / | awk 'NR==2 {gsub("%",""); print $5}')
    echo "$DATE | Disk Usage: ${DISK_USAGE}%" >> "$LOG_FILE"

    if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
        ALERT_MESSAGE="Disk usage is high: ${DISK_USAGE}% (Threshold: ${DISK_THRESHOLD}%)"
        echo "$ALERT_MESSAGE"
        send_email_alert "$ALERT_MESSAGE"
    fi
}

send_email_alert() {
    MESSAGE="$1"
    EMAIL_BODY=$(cat <<EOF
Date: $DATE
Host: $HOSTNAME

ALERT: $MESSAGE

Please check system health immediately.

Regards,
Ramu Prajapati
EOF
)
    echo "$EMAIL_BODY" | mail -s "$EMAIL_SUBJECT" "$TO_EMAIL"
}

# ------------------ Main Script ------------------
echo "--------------------------------------------" >> "$LOG_FILE"
echo "$DATE | Starting Resource Monitoring..." >> "$LOG_FILE"

check_cpu_usage
check_memory_usage
check_disk_usage

echo "$DATE | Monitoring completed." >> "$LOG_FILE"
echo "--------------------------------------------" >> "$LOG_FILE"