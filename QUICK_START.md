# AWS DevSecOps Infrastructure - Quick Start Guide

## 🚀 5-Minute Setup Guide

This guide gets you from zero to deployed infrastructure in the shortest time possible.

---

## ✅ Prerequisites Checklist

Before you begin, ensure you have:

- [ ] AWS account with admin access
- [ ] AWS CLI v2 installed
- [ ] AWS credentials configured (`aws configure`)
- [ ] Terraform >= 1.0 installed
- [ ] EC2 key pair created (or will create during setup)
- [ ] Email address for SNS notifications
- [ ] PowerShell 5.1+ (Windows) or Bash (Linux/Mac)

---

## 📋 Step-by-Step Deployment

### Step 1: Verify Prerequisites (2 minutes)

```powershell
# Check AWS CLI
aws --version
# Expected: aws-cli/2.x.x or higher

# Verify AWS credentials
aws sts get-caller-identity
# Should return your account info

# Check Terraform
terraform version
# Expected: Terraform v1.0 or higher
```

### Step 2: Create EC2 Key Pair (1 minute)

**Option A: Using AWS CLI**
```powershell
# Create key pair
aws ec2 create-key-pair --key-name devsecops-key --query 'KeyMaterial' --output text > devsecops-key.pem

# Move to .ssh directory (Windows)
New-Item -ItemType Directory -Force -Path $HOME\.ssh
Move-Item devsecops-key.pem $HOME\.ssh\

# Set permissions (Windows)
icacls "$HOME\.ssh\devsecops-key.pem" /inheritance:r
icacls "$HOME\.ssh\devsecops-key.pem" /grant:r "$($env:USERNAME):R"
```

**Option B: Using AWS Console**
1. Go to EC2 → Key Pairs
2. Create Key Pair → Name: `devsecops-key`
3. Download and save to `~/.ssh/`

### Step 3: Configure Terraform Variables (2 minutes)

```powershell
# Navigate to terraform directory
cd terraform

# Edit terraform.tfvars
# REQUIRED CHANGES:
# 1. key_name = "devsecops-key"  # Your key pair name
# 2. sns_email_endpoints = ["your-email@example.com"]  # Your email
# 3. allowed_ssh_cidr = ["YOUR_IP/32"]  # Your IP address (optional but recommended)

# Get your IP address
$myIP = (Invoke-WebRequest -Uri "https://api.ipify.org").Content
Write-Host "Your IP: $myIP/32"

# Edit the file with your preferred editor
notepad terraform.tfvars
# or
code terraform.tfvars
```

**Minimal Required Changes in `terraform.tfvars`:**
```hcl
key_name            = "devsecops-key"           # ⚠️ CHANGE THIS
sns_email_endpoints = ["your-email@example.com"] # ⚠️ CHANGE THIS
allowed_ssh_cidr    = ["YOUR_IP/32"]           # ⚠️ CHANGE THIS
```

### Step 4: Initialize Terraform (30 seconds)

```powershell
# Initialize Terraform (downloads providers and modules)
terraform init

# Output should show:
# Terraform has been successfully initialized!
```

### Step 5: Validate Configuration (30 seconds)

```powershell
# Format code (optional but recommended)
terraform fmt -recursive

# Validate syntax
terraform validate

# Output should show:
# Success! The configuration is valid.
```

### Step 6: Preview Infrastructure (1 minute)

```powershell
# Generate execution plan
terraform plan

# Review the plan carefully
# Should show ~50-60 resources to be created
# Look for:
# - VPC and subnets
# - EC2 instances
# - Load balancer
# - Security groups
# - Monitoring resources
```

### Step 7: Deploy Infrastructure (10-15 minutes)

```powershell
# Deploy all resources
terraform apply

# When prompted, review changes and type: yes

# ☕ Take a coffee break - deployment takes 10-15 minutes

# Wait for completion message:
# Apply complete! Resources: XX added, 0 changed, 0 destroyed.
```

### Step 8: Confirm SNS Subscription (1 minute)

1. Check your email inbox
2. Look for: "AWS Notification - Subscription Confirmation"
3. Click "Confirm subscription" link
4. You'll see: "Subscription confirmed!"

### Step 9: Verify Deployment (2 minutes)

```powershell
# View all outputs
terraform output

# Get application URL
$alb_dns = terraform output -raw alb_dns_name
Write-Host "Application URL: http://$alb_dns"

# Get bastion IP
$bastion_ip = terraform output -raw bastion_public_ip
Write-Host "Bastion IP: $bastion_ip"

# Open application in browser
Start-Process "http://$alb_dns"

# ✅ You should see the DevSecOps demo page!
```

### Step 10: Test SSH Access (Optional - 2 minutes)

```powershell
# SSH to bastion host
ssh -i $HOME\.ssh\devsecops-key.pem ubuntu@$bastion_ip

# From bastion, check connectivity
curl http://localhost
aws sts get-caller-identity

# Exit
exit
```

---

## 🎉 Success! You're Done!

Your infrastructure is now running with:
- ✅ VPC with public and private subnets
- ✅ Bastion host for secure access
- ✅ 2 application servers behind load balancer
- ✅ Security groups and IAM roles configured
- ✅ CloudTrail and GuardDuty monitoring
- ✅ CloudWatch alarms and SNS notifications
- ✅ Automated daily backups configured
- ✅ Secrets stored in Secrets Manager

---

## 🔍 Verify Everything in AWS Console

### 1. EC2 Instances
Navigate to: **EC2 → Instances**

You should see:
- 1 bastion host (public subnet, public IP)
- 2 app servers (private subnets, no public IPs)

All should be in "Running" state.

### 2. VPC and Networking
Navigate to: **VPC Dashboard**

Verify:
- 1 VPC created
- 4 subnets (2 public, 2 private)
- 1 Internet Gateway
- 1 NAT Gateway
- Route tables configured

### 3. Load Balancer
Navigate to: **EC2 → Load Balancers**

Check:
- ALB is "Active"
- Target Group shows 2 healthy targets

### 4. Security
Navigate to: **CloudTrail**
- Trail should be "Logging"

Navigate to: **GuardDuty**
- Detector should be "Enabled"

Navigate to: **Secrets Manager**
- 3 secrets created

### 5. Monitoring
Navigate to: **CloudWatch → Alarms**
- Multiple alarms in "OK" or "Insufficient data" state

Navigate to: **CloudWatch → Log Groups**
- Application and CloudTrail log groups

### 6. Backup
Navigate to: **AWS Backup → Backup plans**
- Backup plan active
- Next backup scheduled

---

## 📊 What You've Built

```
                           Internet
                              |
                      [Internet Gateway]
                              |
            +-----------------+------------------+
            |                                    |
      [Public Subnet 1]                  [Public Subnet 2]
            |                                    |
      [Bastion Host]                      [NAT Gateway]
            |                                    |
       [ALB Load Balancer]                      |
            |                                    |
      +-----+------------------------------------+
            |                                    |
      [Private Subnet 1]                 [Private Subnet 2]
            |                                    |
      [App Server 1]                      [App Server 2]

      Monitoring:                        Backup:
      - CloudTrail                       - AWS Backup (Daily)
      - GuardDuty                        - S3 Bucket
      - CloudWatch                       - Recovery VPC
      - SNS Alerts
```

---

## 🧪 Quick Tests

### Test 1: Application Accessibility
```powershell
$alb_dns = terraform output -raw alb_dns_name
Invoke-WebRequest -Uri "http://$alb_dns"
# Should return HTML page
```

### Test 2: Load Balancing
```powershell
# Make multiple requests
1..5 | ForEach-Object {
    $response = Invoke-WebRequest -Uri "http://$alb_dns"
    $response.Content
}
# Should see different server names
```

### Test 3: Health Check
```powershell
Invoke-WebRequest -Uri "http://$alb_dns/health"
# Should return "healthy"
```

### Test 4: SSH Access
```powershell
$bastion_ip = terraform output -raw bastion_public_ip
ssh -i ~/.ssh/devsecops-key.pem ubuntu@$bastion_ip hostname
# Should return bastion hostname
```

---

## 💰 Cost Tracking

```powershell
# Check estimated monthly cost
# AWS Console → Billing Dashboard → Cost Explorer

# Expected monthly cost: ~$100-105
# Breakdown:
# - NAT Gateway: $32/month
# - EC2 instances: $30/month
# - ALB: $22/month
# - Other services: $20/month
```

---

## 🛑 Cleanup (When Done Testing)

**⚠️ WARNING: This will delete ALL infrastructure!**

```powershell
# Review what will be destroyed
terraform plan -destroy

# Destroy everything
terraform destroy

# Type 'yes' when prompted

# Manually empty and delete S3 buckets (if needed)
# AWS Console → S3 → Select bucket → Empty → Delete
```

---

## 🚨 Common Issues

### Issue: "InvalidKeyPair.NotFound"
**Solution**: Key pair name in `terraform.tfvars` doesn't match AWS
```powershell
# List your key pairs
aws ec2 describe-key-pairs --query 'KeyPairs[*].KeyName'
# Update key_name in terraform.tfvars
```

### Issue: "InsufficientInstanceCapacity"
**Solution**: Change instance type or availability zone
```hcl
# In terraform.tfvars, try:
instance_type = "t3.small"  # or t2.micro
availability_zones = ["us-east-1b", "us-east-1c"]
```

### Issue: Can't SSH to bastion
**Solution**: Check your IP address
```powershell
# Get your current IP
$myIP = (Invoke-WebRequest -Uri "https://api.ipify.org").Content
Write-Host "Update allowed_ssh_cidr to: ['$myIP/32']"
# Update terraform.tfvars and apply
terraform apply
```

### Issue: Health checks failing
**Solution**: Wait 2-3 minutes for user data script to complete
```powershell
# Check target health
aws elbv2 describe-target-health --target-group-arn <arn>
```

For more issues, see **TROUBLESHOOTING.md**

---

## 📚 Next Steps

### Learn More
1. **Review Architecture**: See PROJECT_SUMMARY.md
2. **Video Tutorial**: Follow TUTORIAL_GUIDE.md
3. **Security**: Check SECURITY_CHECKLIST.md
4. **Deep Dive**: Read terraform/README.md

### Customize Infrastructure
1. Add HTTPS with ACM certificate
2. Configure Auto Scaling
3. Add RDS database
4. Enable AWS WAF
5. Set up multi-region deployment

### Practice Operations
1. Connect via Systems Manager (SSM)
2. Test backup and restore
3. Trigger CloudWatch alarms
4. Review CloudTrail logs
5. Analyze GuardDuty findings

---

## 📞 Get Help

**Documentation:**
- [terraform/README.md](terraform/README.md) - Detailed Terraform guide
- [TUTORIAL_GUIDE.md](TUTORIAL_GUIDE.md) - Complete tutorial
- [TROUBLESHOOTING.md](TROUBLESHOOTING.md) - Solutions to common issues
- [SECURITY_CHECKLIST.md](SECURITY_CHECKLIST.md) - Security best practices

**Community:**
- GitHub Issues
- Terraform Forums
- AWS Forums
- Stack Overflow

---

## ✅ Deployment Checklist

Use this checklist to track your progress:

- [ ] AWS CLI installed and configured
- [ ] Terraform installed (version >= 1.0)
- [ ] EC2 key pair created
- [ ] `terraform.tfvars` customized with:
  - [ ] Key pair name
  - [ ] Email address
  - [ ] SSH CIDR (your IP)
- [ ] `terraform init` completed successfully
- [ ] `terraform validate` passed
- [ ] `terraform plan` reviewed
- [ ] `terraform apply` completed (~10-15 min)
- [ ] SNS email subscription confirmed
- [ ] Application accessible via ALB URL
- [ ] Bastion SSH access working
- [ ] All resources verified in AWS Console
- [ ] Cost tracking enabled

---

**🎓 Congratulations!**

You've successfully deployed a production-ready AWS infrastructure with:
- ✅ Security best practices
- ✅ Automated monitoring
- ✅ Disaster recovery
- ✅ High availability

**Time to deploy**: ~25 minutes (10-15 for Terraform, rest for setup)

Now explore the other documentation files to learn more about what you've built!
