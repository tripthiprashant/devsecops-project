#!/bin/bash
# Script to set up GitHub secrets for CI/CD pipeline
# Usage: ./setup-github-secrets.sh

set -e

echo "════════════════════════════════════════════════════════════════"
echo "           GitHub Secrets Setup for CI/CD Pipeline              "
echo "════════════════════════════════════════════════════════════════"
echo ""

# Check if gh CLI is installed
if ! command -v gh &> /dev/null; then
    echo "❌ GitHub CLI (gh) is not installed"
    echo "Install from: https://cli.github.com/"
    exit 1
fi

# Check if logged in
if ! gh auth status &> /dev/null; then
    echo "❌ Not logged in to GitHub CLI"
    echo "Run: gh auth login"
    exit 1
fi

echo "✅ GitHub CLI is ready"
echo ""

# Function to set secret
set_secret() {
    local secret_name=$1
    local secret_description=$2
    local is_file=$3
    
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Setting: $secret_name"
    echo "Description: $secret_description"
    echo ""
    
    if [ "$is_file" == "true" ]; then
        read -p "Enter file path: " secret_value
        if [ ! -f "$secret_value" ]; then
            echo "⚠️  File not found: $secret_value"
            read -p "Skip this secret? (y/n): " skip
            if [ "$skip" == "y" ]; then
                echo "⏭️  Skipped"
                return
            fi
        else
            gh secret set "$secret_name" < "$secret_value"
            echo "✅ Secret set from file"
        fi
    else
        read -p "Enter value (leave empty to skip): " secret_value
        if [ -z "$secret_value" ]; then
            echo "⏭️  Skipped"
            return
        fi
        echo "$secret_value" | gh secret set "$secret_name"
        echo "✅ Secret set"
    fi
    echo ""
}

# AWS ROLE ARN
echo "1️⃣  AWS IAM Role for OIDC Authentication"
echo ""
echo "This is the IAM role that GitHub Actions will assume."
echo "Format: arn:aws:iam::ACCOUNT_ID:role/ROLE_NAME"
echo ""
echo "If you don't have this yet, you can:"
echo "  1. Deploy OIDC module: cd terraform && terraform apply -target=module.oidc"
echo "  2. Or manually create in AWS IAM Console"
echo ""
set_secret "AWS_ROLE_ARN" "IAM role ARN for OIDC" false

# EC2 KEY NAME
echo "2️⃣  EC2 Key Pair Name"
echo ""
echo "Name of your EC2 key pair in AWS (not the file name)."
echo "Example: devsecops-key"
echo ""
set_secret "EC2_KEY_NAME" "EC2 key pair name" false

# SNS EMAIL
echo "3️⃣  SNS Email Address"
echo ""
echo "Email address for CloudWatch alarm notifications."
echo "Example: your-email@example.com"
echo ""
set_secret "SNS_EMAIL" "Email for SNS notifications" false

# ALLOWED SSH CIDR
echo "4️⃣  Allowed SSH CIDR"
echo ""
echo "Your IP address in CIDR notation for SSH access."
echo "Get your IP: curl https://api.ipify.org"
echo "Example: 1.2.3.4/32"
echo ""
CURRENT_IP=$(curl -s https://api.ipify.org)
echo "Your current IP: $CURRENT_IP"
echo "Suggested value: $CURRENT_IP/32"
echo ""
set_secret "ALLOWED_SSH_CIDR" "IP address for SSH access" false

# SSH PRIVATE KEY
echo "5️⃣  SSH Private Key"
echo ""
echo "Full content of your SSH private key file."
echo "Path to key file (e.g., ~/.ssh/devsecops-key.pem)"
echo ""
set_secret "SSH_PRIVATE_KEY" "SSH private key content" true

# Summary
echo "════════════════════════════════════════════════════════════════"
echo "                     Setup Complete!                             "
echo "════════════════════════════════════════════════════════════════"
echo ""

echo "📋 Verifying secrets..."
echo ""

gh secret list

echo ""
echo "✅ All secrets are configured!"
echo ""
echo "Next steps:"
echo "  1. Test workflows: gh workflow run checkov.yml"
echo "  2. Deploy infrastructure: gh workflow run terraform-ci.yml -f action=plan"
echo "  3. Full deployment: gh workflow run full-deployment.yml -f terraform_action=apply"
echo ""
