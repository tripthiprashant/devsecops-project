#!/bin/bash
# Bastion Host User Data Script
# This script runs on first boot to configure the bastion host

set -e

# Update system packages
apt-get update
apt-get upgrade -y

# Set hostname
hostnamectl set-hostname ${hostname}

# Install essential packages
apt-get install -y \
    curl \
    wget \
    vim \
    htop \
    net-tools \
    unzip \
    jq

# Install AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install
rm -rf aws awscliv2.zip

# Install AWS Systems Manager agent (should be pre-installed on Ubuntu)
snap start amazon-ssm-agent

# Configure SSH hardening
cat >> /etc/ssh/sshd_config <<EOF

# Security hardening
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3
ClientAliveInterval 300
ClientAliveCountMax 2
EOF

systemctl restart sshd

# Create banner
cat > /etc/motd <<EOF
#################################################
#                                               #
#   AUTHORIZED ACCESS ONLY                      #
#   ${hostname}                                 #
#   All activity is monitored and logged        #
#                                               #
#################################################
EOF

# Log completion
echo "Bastion host setup completed at $(date)" >> /var/log/user-data.log
