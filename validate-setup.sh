#!/bin/bash
# Validation script to check if CI/CD setup is ready
# Usage: ./validate-setup.sh

set +e

issues=()
warnings=()
successes=()

add_issue() {
    issues+=("$1")
}

add_warning() {
    warnings+=("$1")
}

add_success() {
    successes+=("$1")
}

echo ""
echo "════════════════════════════════════════════════════════════════"
echo "          CI/CD Setup Validation Script                         "
echo "════════════════════════════════════════════════════════════════"
echo ""

# Check 1: Required Tools
echo "1️⃣  Checking required tools..."
echo ""

for tool in terraform aws gh git; do
    echo -n "   Checking $tool..."
    if command -v $tool &> /dev/null; then
        echo " ✅"
        version=$($tool --version 2>&1 | head -n1)
        echo "      Version: $version"
        add_success "$tool is installed"
    else
        echo " ❌"
        add_issue "$tool is not installed"
    fi
done
echo ""

# Check 2: AWS Configuration
echo "2️⃣  Checking AWS configuration..."
echo ""

if aws sts get-caller-identity &> /dev/null; then
    echo "   ✅ AWS CLI is configured"
    account=$(aws sts get-caller-identity --query Account --output text)
    user=$(aws sts get-caller-identity --query Arn --output text)
    echo "      Account: $account"
    echo "      User: $user"
    add_success "AWS CLI configured"
else
    echo "   ❌ AWS CLI is not configured"
    echo "      Run: aws configure"
    add_issue "AWS CLI not configured"
fi
echo ""

# Check 3: GitHub Authentication
echo "3️⃣  Checking GitHub authentication..."
echo ""

if gh auth status &> /dev/null; then
    echo "   ✅ GitHub CLI is authenticated"
    user=$(gh api user --jq '.login' 2>/dev/null)
    echo "      User: $user"
    add_success "GitHub CLI authenticated"
else
    echo "   ❌ GitHub CLI is not authenticated"
    echo "      Run: gh auth login"
    add_issue "GitHub CLI not authenticated"
fi
echo ""

# Check 4: GitHub Secrets
echo "4️⃣  Checking GitHub secrets..."
echo ""

required_secrets=("AWS_ROLE_ARN" "EC2_KEY_NAME" "SNS_EMAIL" "ALLOWED_SSH_CIDR" "SSH_PRIVATE_KEY")

if secrets=$(gh secret list 2>/dev/null); then
    for secret in "${required_secrets[@]}"; do
        echo -n "   Checking $secret..."
        if echo "$secrets" | grep -q "$secret"; then
            echo " ✅"
            add_success "Secret $secret exists"
        else
            echo " ❌"
            add_issue "Secret $secret is missing"
        fi
    done
else
    echo "   ⚠️  Could not check secrets"
    add_warning "Could not verify GitHub secrets"
fi
echo ""

# Check 5: EC2 Key Pair
echo "5️⃣  Checking EC2 key pair..."
echo ""

key_path="$HOME/.ssh/devsecops-key.pem"
echo "   Looking for key at: $key_path"

if [ -f "$key_path" ]; then
    echo "   ✅ SSH key file exists"
    permissions=$(stat -c %a "$key_path" 2>/dev/null || stat -f %A "$key_path" 2>/dev/null)
    echo "      Permissions: $permissions"
    if [ "$permissions" != "600" ]; then
        echo "      ⚠️  Permissions should be 600"
        add_warning "SSH key permissions should be 600"
    fi
    add_success "SSH key file found"
else
    echo "   ❌ SSH key file not found"
    echo "      Create key: aws ec2 create-key-pair --key-name devsecops-key"
    add_issue "SSH key file not found at $key_path"
fi

# Check if key exists in AWS
if aws ec2 describe-key-pairs --key-names devsecops-key &> /dev/null; then
    echo "   ✅ Key pair exists in AWS"
    add_success "EC2 key pair exists in AWS"
else
    echo "   ⚠️  Key pair not found in AWS"
    add_warning "EC2 key pair not found in AWS (may need to create)"
fi
echo ""

# Check 6: Terraform Files
echo "6️⃣  Checking Terraform files..."
echo ""

if [ -d "terraform" ]; then
    echo "   ✅ Terraform directory exists"
    
    tf_files=("versions.tf" "provider.tf" "variables.tf" "terraform.tfvars" "main.tf" "outputs.tf")
    
    for file in "${tf_files[@]}"; do
        echo -n "   Checking $file..."
        if [ -f "terraform/$file" ]; then
            echo " ✅"
        else
            echo " ❌"
            add_issue "Terraform file missing: $file"
        fi
    done
    
    add_success "Terraform directory structure valid"
else
    echo "   ❌ Terraform directory not found"
    add_issue "Terraform directory not found"
fi
echo ""

# Check 7: GitHub Workflows
echo "7️⃣  Checking GitHub workflows..."
echo ""

if [ -d ".github/workflows" ]; then
    echo "   ✅ Workflows directory exists"
    
    workflows=("checkov.yml" "docker-ci.yml" "terraform-ci.yml" "full-deployment.yml")
    
    for workflow in "${workflows[@]}"; do
        echo -n "   Checking $workflow..."
        if [ -f ".github/workflows/$workflow" ]; then
            size=$(wc -c < ".github/workflows/$workflow")
            if [ "$size" -gt 0 ]; then
                echo " ✅ ($size bytes)"
            else
                echo " ⚠️  (empty file)"
                add_warning "Workflow file is empty: $workflow"
            fi
        else
            echo " ❌"
            add_issue "Workflow file missing: $workflow"
        fi
    done
    
    add_success "GitHub workflows configured"
else
    echo "   ❌ Workflows directory not found"
    add_issue "GitHub workflows directory not found"
fi
echo ""

# Check 8: Ansible Files
echo "8️⃣  Checking Ansible files..."
echo ""

if [ -d "ansible" ]; then
    echo "   ✅ Ansible directory exists"
    
    ansible_files=(
        "ansible.cfg"
        "inventory/hosts.ini"
        "playbooks/prepare_servers.yml"
        "playbooks/deploy_application.yml"
    )
    
    for file in "${ansible_files[@]}"; do
        echo -n "   Checking $file..."
        if [ -f "ansible/$file" ]; then
            echo " ✅"
        else
            echo " ❌"
            add_issue "Ansible file missing: $file"
        fi
    done
    
    add_success "Ansible directory structure valid"
else
    echo "   ❌ Ansible directory not found"
    add_issue "Ansible directory not found"
fi
echo ""

# Summary
echo "════════════════════════════════════════════════════════════════"
echo "                        Summary                                  "
echo "════════════════════════════════════════════════════════════════"
echo ""

echo "✅ Successes: ${#successes[@]}"
if [ ${#successes[@]} -gt 0 ] && [ ${#successes[@]} -le 5 ]; then
    for success in "${successes[@]}"; do
        echo "   • $success"
    done
fi

echo ""
echo "⚠️  Warnings: ${#warnings[@]}"
if [ ${#warnings[@]} -gt 0 ]; then
    for warning in "${warnings[@]}"; do
        echo "   • $warning"
    done
fi

echo ""
echo "❌ Issues: ${#issues[@]}"
if [ ${#issues[@]} -gt 0 ]; then
    for issue in "${issues[@]}"; do
        echo "   • $issue"
    done
fi

echo ""

# Overall status
if [ ${#issues[@]} -eq 0 ]; then
    echo "🎉 Setup validation PASSED!"
    echo ""
    echo "You are ready to deploy!"
    echo ""
    echo "Next steps:"
    echo "  1. Review terraform/terraform.tfvars"
    echo "  2. Deploy: gh workflow run terraform-ci.yml -f action=plan"
    echo "  3. Apply: gh workflow run terraform-ci.yml -f action=apply"
    exit 0
else
    echo "⚠️  Setup validation FAILED"
    echo ""
    echo "Please fix the issues above before deploying."
    echo ""
    echo "For help, see:"
    echo "  • DEPLOYMENT_GUIDE.md"
    echo "  • CI_CD_SETUP.md"
    exit 1
fi
