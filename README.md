Mock IT Support Ticket

Ticket ID: INC-2025-0815-004
Priority: High
Opened By: WebOps Monitoring Bot
Date/Time: 2025-08-15 10:15:00 UTC
Assigned To: Miracle Golden (Technical Support / Cloud Engineer)

Issue Summary

Automated monitoring detected that the Nginx web service on production EC2 instance i-0abcd1234ef567890 in us-east-1 region has stopped responding.
The alert was triggered by a health check failure.

Impact

The company’s marketing website was unavailable to customers for ~2 minutes.

Potential loss of lead conversions during downtime.

Troubleshooting Steps Taken

Verified Nginx Status

Found nginx service was inactive.

Error message: Unit nginx.service not found (indicating missing installation).

Checked System Resources

CPU usage: Normal (12%).

Disk usage: Normal (37%).

Verified AWS CLI Configuration

AWS CLI was not installed and credentials were missing on the instance.

Investigated Security Group

Security group for the EC2 instance required inspection to ensure web traffic (port 80/443) was open.

Resolution

Installed Nginx and started the service.

Installed and configured AWS CLI v2 with proper IAM credentials.

Restarted the EC2 instance for changes to take effect.

Verified security group inbound rules allowed HTTP (80) and HTTPS (443) traffic.

Web service restored successfully.

Root Cause

Nginx service was never installed after a recent AMI change during a server migration, causing the health check to fail.

Preventive Actions

Added support_bot.sh script to automation pipeline to check and fix missing dependencies.

Enabled cloud-init script during EC2 boot to install essential services automatically.

Set up a CloudWatch alarm to alert if Nginx is inactive for more than 1 minute.

Attachments in GitHub Repo

support_bot.sh — Automation script used for troubleshooting.

support_bot.log — Execution log showing detection, resolution, and validation steps.
