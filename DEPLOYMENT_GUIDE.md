# Complete Deployment Guide

## 📋 Overview

This guide walks you through deploying the complete DevSecOps infrastructure from scratch.

**Estimated Time**: 45-60 minutes
**Difficulty**: Intermediate

---

## 🎯 Deployment Flow

```
1. Prerequisites Setup (10 min)
   ↓
2. AWS OIDC Configuration (5 min)
   ↓
3. GitHub Secrets Setup (5 min)
   ↓
4. Infrastructure Deployment (15 min)
   ↓
5. Application Deployment (10 min)
   ↓
6. Verification & Testing (10 min)
```

---

## Step 1: Prerequisites Setup (10 minutes)

### 1.1 Install Required Tools

**Windows (PowerShell):**
```powershell
# Install Chocolatey (if not installed)
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

# Install tools
choco install terraform awscli gh -y

# Verify installations
terraform version
aws --version
gh --version
```

**Linux/Mac:**
```bash
# Terraform
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform

# AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# GitHub CLI
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
sudo apt update && sudo apt install gh

# Verify
terraform version
aws --version
gh --version
```

### 1.2 Configure AWS CLI

```bash
# Configure with your AWS credentials
aws configure

# Enter:
# - AWS Access Key ID
# - AWS Secret Access Key
# - Default region: ap-south-1 (or your preferred region)
# - Output format: json

# Verify
aws sts get-caller-identity
```

### 1.3 Authenticate GitHub CLI

```bash
# Login to GitHub
gh auth login

# Select:
# - GitHub.com
# - HTTPS
# - Authenticate with browser or token

# Verify
gh auth status
```

### 1.4 Create EC2 Key Pair

```bash
# Create key pair in AWS
aws ec2 create-key-pair \
  --key-name devsecops-key \
  --query 'KeyMaterial' \
  --output text > ~/.ssh/devsecops-key.pem

# Set permissions
chmod 600 ~/.ssh/devsecops-key.pem

# Or create via AWS Console:
# EC2 → Key Pairs → Create Key Pair → Download
```

---

## Step 2: AWS OIDC Configuration (5 minutes)

### Option A: Using Terraform (Recommended)

```bash
cd terraform

# Enable OIDC in terraform.tfvars
# Set: enable_github_oidc = true
# Set: github_org = "your-github-username"
# Set: github_repo = "your-repo-name"

# Deploy OIDC only
terraform init
terraform plan -target=module.oidc
terraform apply -target=module.oidc

# Get role ARN
terraform output github_actions_role_arn
```

### Option B: Manual Setup

1. **Create OIDC Provider**:
   - AWS IAM → Identity providers → Add provider
   - Provider type: OpenID Connect
   - Provider URL: `https://token.actions.githubusercontent.com`
   - Audience: `sts.amazonaws.com`

2. **Get thumbprint**:
```bash
echo | openssl s_client -servername token.actions.githubusercontent.com -showcerts -connect token.actions.githubusercontent.com:443 2>/dev/null | openssl x509 -fingerprint -noout | cut -d'=' -f2 | tr -d ':' | tr '[:upper:]' '[:lower:]'
```

3. **Create IAM Role**:
   - IAM → Roles → Create role
   - Trusted entity: Web identity
   - Identity provider: token.actions.githubusercontent.com
   - Audience: sts.amazonaws.com
   - Add condition: `StringLike` → `token.actions.githubusercontent.com:sub` → `repo:YOUR_ORG/YOUR_REPO:*`

4. **Attach policies**:
   - PowerUserAccess (for learning)
   - Or custom policy with specific permissions

5. **Note the Role ARN**: `arn:aws:iam::ACCOUNT_ID:role/ROLE_NAME`

---

## Step 3: GitHub Secrets Setup (5 minutes)

### Automated Setup

```bash
# Windows
.\setup-github-secrets.ps1

# Linux/Mac
chmod +x setup-github-secrets.sh
./setup-github-secrets.sh
```

### Manual Setup

```bash
# Set secrets
gh secret set AWS_ROLE_ARN --body "arn:aws:iam::123456789:role/github-actions-role"
gh secret set EC2_KEY_NAME --body "devsecops-key"
gh secret set SNS_EMAIL --body "your-email@example.com"
gh secret set ALLOWED_SSH_CIDR --body "$(curl -s https://api.ipify.org)/32"
gh secret set SSH_PRIVATE_KEY < ~/.ssh/devsecops-key.pem

# Verify
gh secret list
```

**Required Secrets:**

| Secret | Value |
|--------|-------|
| `AWS_ROLE_ARN` | `arn:aws:iam::YOUR_ACCOUNT:role/github-actions-role` |
| `EC2_KEY_NAME` | `devsecops-key` |
| `SNS_EMAIL` | `your-email@example.com` |
| `ALLOWED_SSH_CIDR` | `YOUR_IP/32` |
| `SSH_PRIVATE_KEY` | Contents of `~/.ssh/devsecops-key.pem` |

---

## Step 4: Infrastructure Deployment (15 minutes)

### 4.1 Customize Configuration

```bash
cd terraform

# Edit terraform.tfvars
# Update these values:
# - key_name = "devsecops-key"
# - sns_email_endpoints = ["your-email@example.com"]
# - allowed_ssh_cidr = ["YOUR_IP/32"]
# - aws_region = "ap-south-1" (or your region)
```

### 4.2 Test Locally (Optional)

```bash
# Initialize
terraform init

# Format
terraform fmt -recursive

# Validate
terraform validate

# Plan
terraform plan

# Review the plan carefully
```

### 4.3 Deploy via GitHub Actions

```bash
# Plan infrastructure
gh workflow run terraform-ci.yml -f action=plan

# Watch progress
gh run watch

# Review plan output
gh run view

# Apply infrastructure
gh workflow run terraform-ci.yml -f action=apply

# Wait 10-15 minutes for completion
gh run watch
```

### 4.4 Verify Infrastructure

```bash
# View outputs
gh run view --log | grep "Outputs:"

# Or check in AWS Console:
# - VPC Dashboard: Check VPC, subnets, NAT
# - EC2 Dashboard: Check instances, load balancer
# - IAM: Check roles
# - CloudTrail: Check trail
# - GuardDuty: Check detector
```

---

## Step 5: Application Deployment (10 minutes)

### Option A: Full Pipeline (Recommended)

```bash
# Deploy infrastructure + application
gh workflow run full-deployment.yml \
  -f terraform_action=apply \
  -f deploy_application=true

# Wait 15-20 minutes
gh run watch
```

### Option B: Ansible Only (After Terraform)

```bash
cd ansible

# Update inventory from Terraform outputs
./update-inventory.sh  # Linux/Mac
.\update-inventory.ps1  # Windows

# Test connectivity
ansible all -i inventory/hosts.ini -m ping

# Prepare servers (install Docker, etc.)
ansible-playbook -i inventory/hosts.ini playbooks/prepare_servers.yml

# Deploy application
ansible-playbook -i inventory/hosts.ini playbooks/deploy_application.yml
```

---

## Step 6: Verification & Testing (10 minutes)

### 6.1 Get Application URL

```bash
cd terraform

# Get ALB DNS name
terraform output alb_dns_name

# Or from GitHub Actions
gh run view --log | grep "alb_dns_name"
```

### 6.2 Test Application

```bash
# Get ALB DNS
ALB_DNS=$(terraform output -raw alb_dns_name)

# Test HTTP access
curl http://$ALB_DNS

# Test health endpoints
curl http://$ALB_DNS/health

# Test multiple times (see load balancing)
for i in {1..5}; do
  curl http://$ALB_DNS
  sleep 1
done
```

### 6.3 Verify Services

**In AWS Console:**

1. **EC2 Instances**:
   - 1 bastion (running)
   - 2 app servers (running)

2. **Load Balancer**:
   - Status: Active
   - Target health: 2/2 healthy

3. **CloudWatch**:
   - Log groups created
   - Alarms in OK state

4. **GuardDuty**:
   - Detector enabled
   - No critical findings

5. **Backup**:
   - Backup plan active
   - Next backup scheduled

### 6.4 SSH Access Test

```bash
# Get bastion IP
BASTION_IP=$(terraform output -raw bastion_public_ip)

# SSH to bastion
ssh -i ~/.ssh/devsecops-key.pem ubuntu@$BASTION_IP

# From bastion, SSH to app server
ssh ubuntu@<app-private-ip>

# Check Docker containers
docker ps

# Check application
curl localhost:5001/health
curl localhost:5002/health
curl localhost:5003/health

# Exit
exit
exit
```

### 6.5 Confirm SNS Subscription

1. Check your email
2. Find "AWS Notification - Subscription Confirmation"
3. Click "Confirm subscription"

---

## 🎉 Deployment Complete!

Your infrastructure is now fully deployed and operational!

### Access Points:

- **Application**: `http://<alb-dns-name>`
- **Bastion SSH**: `ssh -i ~/.ssh/devsecops-key.pem ubuntu@<bastion-ip>`
- **AWS Console**: Check all resources
- **GitHub Actions**: Monitor workflows

### What's Running:

✅ VPC with multi-AZ subnets
✅ NAT Gateway for private subnet internet
✅ Bastion host for secure SSH access
✅ 2 application servers behind ALB
✅ Docker containers with 3 microservices
✅ CloudTrail logging all API calls
✅ GuardDuty monitoring for threats
✅ CloudWatch alarms and SNS notifications
✅ Daily automated backups
✅ Isolated recovery VPC

---

## 🔄 Making Changes

### Update Infrastructure

```bash
# 1. Modify terraform.tfvars or module files

# 2. Plan changes
gh workflow run terraform-ci.yml -f action=plan

# 3. Review plan

# 4. Apply changes
gh workflow run terraform-ci.yml -f action=apply
```

### Update Application

```bash
# 1. Modify application code

# 2. Push to GitHub (triggers Docker CI)
git add .
git commit -m "Update application"
git push

# 3. Redeploy via Ansible
cd ansible
ansible-playbook -i inventory/hosts.ini playbooks/deploy_application.yml
```

---

## 🛑 Cleanup (When Done)

### Via GitHub Actions

```bash
# Destroy infrastructure
gh workflow run terraform-ci.yml \
  -f action=destroy \
  -f confirm_destroy=DESTROY

# Wait for completion
gh run watch
```

### Locally

```bash
cd terraform

# Review what will be destroyed
terraform plan -destroy

# Destroy
terraform destroy

# Type 'yes' to confirm
```

### Manual Cleanup

Some resources may need manual deletion:

1. **S3 Buckets**:
```bash
# Empty buckets first
aws s3 rm s3://BUCKET_NAME --recursive

# Then delete
aws s3 rb s3://BUCKET_NAME
```

2. **CloudWatch Log Groups**:
```bash
aws logs describe-log-groups --query 'logGroups[*].logGroupName'
aws logs delete-log-group --log-group-name /aws/...
```

3. **Elastic IPs** (if unattached):
```bash
aws ec2 describe-addresses --query 'Addresses[?AssociationId==null]'
aws ec2 release-address --allocation-id eipalloc-xxx
```

---

## 🐛 Troubleshooting

### Deployment Failed

1. Check workflow logs: `gh run view <run-id> --log`
2. Review error messages
3. Check [CI_CD_SETUP.md](CI_CD_SETUP.md) troubleshooting section
4. Check [TROUBLESHOOTING.md](TROUBLESHOOTING.md)

### Application Not Accessible

1. Check ALB target health in AWS Console
2. SSH to instance and check Docker: `docker compose ps`
3. View logs: `docker compose logs`
4. Check security groups allow traffic

### SSH Connection Failed

1. Verify bastion IP: `terraform output bastion_public_ip`
2. Check security group allows your IP
3. Verify key permissions: `ls -l ~/.ssh/devsecops-key.pem`
4. Test: `ssh -v -i ~/.ssh/devsecops-key.pem ubuntu@<bastion-ip>`

---

## 📚 Next Steps

- Review [SECURITY_CHECKLIST.md](SECURITY_CHECKLIST.md)
- Set up monitoring dashboards
- Configure alerting rules
- Test backup and restore procedures
- Set up staging environment
- Implement blue-green deployments

---

## 🎓 Learning Resources

- [Terraform AWS Provider Docs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [GitHub Actions Documentation](https://docs.github.com/actions)
- [Ansible Documentation](https://docs.ansible.com/)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)

---

**Congratulations on completing your DevSecOps deployment!** 🚀
