# Troubleshooting Guide - AWS DevSecOps Infrastructure

This guide provides solutions to common issues you might encounter while deploying this infrastructure.

---

## Table of Contents
1. [AWS CLI and Credentials](#aws-cli-and-credentials)
2. [Terraform Installation](#terraform-installation)
3. [Terraform Initialization](#terraform-initialization)
4. [EC2 and Networking](#ec2-and-networking)
5. [Load Balancer](#load-balancer)
6. [Monitoring and Logging](#monitoring-and-logging)
7. [Backup and Recovery](#backup-and-recovery)
8. [State Management](#state-management)
9. [Cost Issues](#cost-issues)

---

## AWS CLI and Credentials

### Error: NoCredentialProviders
```
Error: NoCredentialProviders: no valid providers in chain
```

**Cause**: AWS credentials not configured

**Solution**:
```powershell
# Configure AWS CLI
aws configure

# Or set environment variables
$env:AWS_ACCESS_KEY_ID = "YOUR_ACCESS_KEY"
$env:AWS_SECRET_ACCESS_KEY = "YOUR_SECRET_KEY"
$env:AWS_REGION = "us-east-1"

# Verify credentials
aws sts get-caller-identity
```

### Error: Access Denied
```
Error: Error creating EC2 Instance: UnauthorizedOperation: You are not authorized to perform this operation
```

**Cause**: IAM user lacks required permissions

**Solution**:
1. Check IAM user permissions in AWS Console
2. Attach `PowerUserAccess` or `AdministratorAccess` policy (for learning)
3. For production, create custom policy with specific permissions

### Error: MFA Required
```
Error: Access denied: MFA required
```

**Cause**: AWS account requires MFA for API calls

**Solution**:
```powershell
# Use aws-mfa or similar tool to get temporary credentials
aws sts get-session-token --serial-number arn:aws:iam::ACCOUNT_ID:mfa/USERNAME --token-code 123456

# Set returned temporary credentials
$env:AWS_ACCESS_KEY_ID = "TEMPORARY_KEY"
$env:AWS_SECRET_ACCESS_KEY = "TEMPORARY_SECRET"
$env:AWS_SESSION_TOKEN = "TEMPORARY_TOKEN"
```

---

## Terraform Installation

### Terraform Command Not Found
```
terraform: The term 'terraform' is not recognized
```

**Cause**: Terraform not installed or not in PATH

**Solution (Windows)**:
```powershell
# Option 1: Using Chocolatey
choco install terraform

# Option 2: Manual installation
# 1. Download from https://www.terraform.io/downloads
# 2. Extract to C:\terraform
# 3. Add to PATH:
$env:PATH += ";C:\terraform"
# Or add permanently via System Properties > Environment Variables

# Verify installation
terraform version
```

### Terraform Version Too Old
```
Error: Unsupported Terraform Core version
```

**Cause**: Terraform version < 1.0

**Solution**:
```powershell
# Upgrade Terraform
choco upgrade terraform

# Or download latest version manually
# Check version
terraform version
```

---

## Terraform Initialization

### Error: Failed to Initialize Provider
```
Error: Failed to query available provider packages
```

**Cause**: Network issue or provider registry unavailable

**Solution**:
```powershell
# Clear Terraform cache
Remove-Item -Recurse -Force .terraform

# Re-initialize
terraform init

# If behind proxy, set environment variables
$env:HTTP_PROXY = "http://proxy:8080"
$env:HTTPS_PROXY = "http://proxy:8080"
```

### Error: Backend Configuration Changed
```
Error: Backend configuration changed
```

**Cause**: Backend settings modified after initialization

**Solution**:
```powershell
# Re-initialize with migration
terraform init -migrate-state

# Or reconfigure backend
terraform init -reconfigure
```

### Error: Module Not Found
```
Error: Module not installed
```

**Cause**: Modules not downloaded

**Solution**:
```powershell
# Initialize to download modules
terraform init

# Force module update
terraform init -upgrade
```

---

## EC2 and Networking

### Error: InvalidKeyPair.NotFound
```
Error: InvalidKeyPair.NotFound: The key pair 'devsecops-key' does not exist
```

**Cause**: SSH key pair doesn't exist in AWS

**Solution**:
```powershell
# Option 1: Create key pair via AWS CLI
aws ec2 create-key-pair --key-name devsecops-key --query 'KeyMaterial' --output text > devsecops-key.pem

# Move to .ssh directory
Move-Item devsecops-key.pem $HOME\.ssh\

# Option 2: Create via AWS Console
# EC2 > Key Pairs > Create Key Pair

# Option 3: Use existing key
# Update terraform.tfvars with existing key name
key_name = "your-existing-key"
```

### Error: InsufficientInstanceCapacity
```
Error: InsufficientInstanceCapacity: We currently do not have sufficient t3.micro capacity
```

**Cause**: AWS out of capacity for specific instance type in AZ

**Solution**:
```hcl
# Edit terraform.tfvars - try different instance type
instance_type = "t3.small"  # or t2.micro, t3a.micro

# Or change availability zones
availability_zones = ["us-east-1b", "us-east-1c"]

# Then apply again
terraform apply
```

### Error: VPC CIDR Conflict
```
Error: InvalidVpc.Range: The CIDR '10.0.0.0/16' conflicts with another subnet
```

**Cause**: VPC CIDR overlaps with existing VPC

**Solution**:
```hcl
# Edit terraform.tfvars with different CIDR
vpc_cidr = "10.1.0.0/16"
public_subnet_cidrs = ["10.1.1.0/24", "10.1.2.0/24"]
private_subnet_cidrs = ["10.1.11.0/24", "10.1.12.0/24"]

terraform apply
```

### Error: Cannot SSH to Bastion
```
Connection timed out
```

**Cause**: Security group blocking your IP or wrong key

**Solutions**:

**Check Security Group**:
```powershell
# Get your current IP
$myIP = (Invoke-WebRequest -Uri "https://api.ipify.org").Content
Write-Host "Your IP: $myIP"

# Update terraform.tfvars
allowed_ssh_cidr = ["$myIP/32"]

terraform apply
```

**Check SSH Key Permissions (Windows)**:
```powershell
# Set correct permissions on private key
icacls "$HOME\.ssh\devsecops-key.pem" /inheritance:r
icacls "$HOME\.ssh\devsecops-key.pem" /grant:r "$($env:USERNAME):R"
```

**Verify Instance is Running**:
```powershell
# Check instance status
aws ec2 describe-instances --instance-ids i-xxxxx --query 'Reservations[0].Instances[0].State.Name'
```

### Error: NAT Gateway Limit Exceeded
```
Error: NatGatewayLimitExceeded: You have reached the maximum number of NAT gateways
```

**Cause**: AWS account limit reached

**Solution**:
```hcl
# Use single NAT Gateway
# Edit terraform.tfvars
single_nat_gateway = true

terraform apply

# Or request limit increase from AWS Support
```

---

## Load Balancer

### ALB Health Checks Failing
```
Target health: unhealthy
```

**Causes and Solutions**:

**1. Security Group Blocking Traffic**:
```powershell
# Verify app security group allows traffic from ALB SG
# AWS Console: EC2 > Security Groups > app-sg
# Should have rule: Allow port 80 from alb-sg
```

**2. Application Not Running**:
```powershell
# SSH to instance via bastion
ssh -i ~/.ssh/devsecops-key.pem -J ubuntu@<bastion-ip> ubuntu@<app-ip>

# Check if Nginx is running
sudo systemctl status nginx

# Check application port
curl localhost:80

# Check user data logs
sudo cat /var/log/cloud-init-output.log
```

**3. Incorrect Health Check Path**:
```hcl
# Edit terraform.tfvars if your app uses different path
health_check_path = "/health"  # or "/" or "/api/health"

terraform apply
```

**4. Instance Taking Too Long to Initialize**:
```
# Wait 2-3 minutes for user data script to complete
# Check in AWS Console: Target Groups > Targets > Health status
```

### Error: ALB DNS Not Resolving
```
Could not resolve host: xxx.us-east-1.elb.amazonaws.com
```

**Cause**: ALB still being created or DNS propagation

**Solution**:
```powershell
# Wait 2-3 minutes for DNS propagation

# Check ALB status
aws elbv2 describe-load-balancers --names <alb-name> --query 'LoadBalancers[0].State.Code'

# Should return: active

# Test with IP instead of DNS temporarily
nslookup <alb-dns-name>
```

---

## Monitoring and Logging

### SNS Email Not Received
**Cause**: Subscription not confirmed

**Solution**:
1. Check spam/junk folder for confirmation email
2. Check SNS console: Topics > Subscriptions > Status should be "Confirmed"
3. If pending, resend confirmation:
```powershell
aws sns list-subscriptions-by-topic --topic-arn <topic-arn>
# Click confirmation link in email
```

### CloudTrail Not Logging
```
No events showing in CloudTrail
```

**Cause**: CloudTrail takes 15 minutes to start logging

**Solution**:
```powershell
# Wait 15 minutes after creation

# Verify trail is logging
aws cloudtrail get-trail-status --name <trail-name>

# Check S3 bucket for logs
aws s3 ls s3://<cloudtrail-bucket-name>/AWSLogs/
```

### CloudWatch Logs Not Appearing
**Cause**: IAM role lacks permissions or agent not running

**Solution**:
```powershell
# SSH to instance
ssh -i ~/.ssh/devsecops-key.pem ubuntu@<instance-ip>

# Check if agent is running (should be built-in on Ubuntu)
sudo systemctl status amazon-cloudwatch-agent

# Check IAM role
aws sts get-caller-identity
# Should show EC2 role

# Manually push test log
aws logs create-log-stream --log-group-name /aws/<project>/application --log-stream-name test
aws logs put-log-events --log-group-name /aws/<project>/application --log-stream-name test --log-events timestamp=$(date +%s000),message="Test message"
```

---

## Backup and Recovery

### Backup Job Failing
```
Backup job failed: Access Denied
```

**Cause**: Backup IAM role lacks permissions

**Solution**:
```powershell
# Verify backup role has correct policies
aws iam list-attached-role-policies --role-name <backup-role-name>

# Should include:
# - AWSBackupServiceRolePolicyForBackup
# - AWSBackupServiceRolePolicyForRestores

# Verify resources are tagged correctly
aws ec2 describe-instances --filters "Name=tag:Backup,Values=true"
```

### Restore Failing
```
Error: Unable to restore: InvalidSubnet
```

**Cause**: Trying to restore to wrong VPC/subnet

**Solution**:
1. Use recovery VPC and subnet from outputs:
```powershell
terraform output recovery_vpc_id
terraform output recovery_subnet_id
```

2. In AWS Backup restore wizard, select these resources

### Backup Not Running on Schedule
**Cause**: Backup plan schedule incorrect or no resources tagged

**Solution**:
```powershell
# Verify backup plan schedule
aws backup get-backup-plan --backup-plan-id <plan-id>

# Verify resources are tagged
aws resourcegroupstaggingapi get-resources --tag-filters Key=Backup,Values=true

# Manually trigger backup to test
# AWS Console: AWS Backup > Protected resources > Create on-demand backup
```

---

## State Management

### State Lock Error
```
Error: Error acquiring the state lock
```

**Cause**: Previous Terraform run crashed without releasing lock

**Solution**:
```powershell
# Check DynamoDB for lock
aws dynamodb scan --table-name terraform-state-lock

# Force unlock (use with caution!)
terraform force-unlock <lock-id>

# If that fails, manually delete lock from DynamoDB
aws dynamodb delete-item --table-name terraform-state-lock --key '{"LockID":{"S":"<lock-id>"}}'
```

### State Drift Detected
```
Warning: Resource outside of Terraform management
```

**Cause**: Manual changes in AWS Console

**Solution**:
```powershell
# View current state
terraform show

# Refresh state from AWS
terraform refresh

# See what changed
terraform plan

# Option 1: Apply to match Terraform config
terraform apply

# Option 2: Import manual changes
terraform import <resource-type>.<resource-name> <aws-id>
```

### State File Corrupted
```
Error: Failed to load state: invalid character
```

**Cause**: State file corruption

**Solution**:
```powershell
# Restore from backup
Copy-Item terraform.tfstate.backup terraform.tfstate

# Or if using S3 backend, restore from S3 version
aws s3api list-object-versions --bucket <state-bucket> --prefix terraform.tfstate

# Download previous version
aws s3api get-object --bucket <state-bucket> --key terraform.tfstate --version-id <version-id> terraform.tfstate
```

---

## Cost Issues

### Unexpected High Costs
**Common culprits**:

1. **NAT Gateway** (~$32/month each)
```hcl
# Solution: Use single NAT for dev
single_nat_gateway = true
```

2. **Elastic IPs** (charged when not attached)
```powershell
# Check for unattached EIPs
aws ec2 describe-addresses --query 'Addresses[?AssociationId==null]'

# Release unattached EIPs
aws ec2 release-address --allocation-id eipalloc-xxxxx
```

3. **EBS Volumes** (from deleted instances)
```powershell
# Find unattached volumes
aws ec2 describe-volumes --filters Name=status,Values=available

# Delete unattached volumes
aws ec2 delete-volume --volume-id vol-xxxxx
```

4. **Load Balancer** (~$22/month)
```
# If not needed, remove from terraform
# Comment out module "alb" in main.tf
```

5. **Data Transfer**
```
# Minimize cross-AZ traffic
# Use single_nat_gateway = true
# Keep communication within same AZ
```

### How to Check Costs
```powershell
# View cost by service (last 30 days)
aws ce get-cost-and-usage --time-period Start=2024-01-01,End=2024-01-31 --granularity MONTHLY --metrics BlendedCost --group-by Type=SERVICE

# Or use AWS Console:
# Billing Dashboard > Cost Explorer
# Filter by tag: Project = devsecops-demo
```

---

## General Troubleshooting Steps

### Step 1: Check Terraform Version
```powershell
terraform version
# Should be >= 1.0
```

### Step 2: Validate Configuration
```powershell
terraform fmt -recursive
terraform validate
```

### Step 3: Check AWS Credentials
```powershell
aws sts get-caller-identity
aws ec2 describe-regions
```

### Step 4: Review Terraform Plan
```powershell
terraform plan
# Review all changes carefully
```

### Step 5: Check Terraform State
```powershell
terraform state list
terraform show
```

### Step 6: Enable Terraform Debug Logging
```powershell
$env:TF_LOG = "DEBUG"
$env:TF_LOG_PATH = "terraform-debug.log"
terraform apply
```

### Step 7: Check AWS CloudTrail
```
AWS Console > CloudTrail > Event History
# Search for failed API calls
```

### Step 8: Review Resource Limits
```powershell
# Check EC2 limits
aws service-quotas list-service-quotas --service-code ec2 --query 'Quotas[?QuotaName==`Running On-Demand Standard (A, C, D, H, I, M, R, T, Z) instances`]'

# Request limit increase if needed
```

---

## Getting Help

### Community Resources
- [Terraform AWS Provider GitHub](https://github.com/hashicorp/terraform-provider-aws/issues)
- [AWS Forums](https://forums.aws.amazon.com/)
- [Stack Overflow - Terraform Tag](https://stackoverflow.com/questions/tagged/terraform)
- [HashiCorp Discuss](https://discuss.hashicorp.com/)

### AWS Support
- For billing issues: AWS Support Center
- For technical issues: Create support case
- For limit increases: Service Quotas > Request increase

### Logs to Check
1. **Terraform**: `terraform-debug.log` (with TF_LOG=DEBUG)
2. **AWS CloudTrail**: Event history in console
3. **EC2 User Data**: `/var/log/cloud-init-output.log`
4. **CloudWatch Logs**: Application log group
5. **System Logs**: `/var/log/syslog` or `/var/log/messages`

---

## Quick Reference: Error Codes

| Error Code | Meaning | Common Solution |
|-----------|---------|----------------|
| InvalidKeyPair.NotFound | SSH key doesn't exist | Create key pair in EC2 console |
| UnauthorizedOperation | Permission denied | Check IAM permissions |
| InsufficientInstanceCapacity | No capacity in AZ | Change instance type or AZ |
| ResourceLimitExceeded | AWS quota reached | Request limit increase |
| InvalidVpc.Range | CIDR conflict | Use different CIDR range |
| DependencyViolation | Resource in use | Delete dependent resources first |
| InvalidGroup.Duplicate | Security group exists | Import or use unique name |

---

**Still having issues?**

1. Check the README.md for configuration details
2. Review TUTORIAL_GUIDE.md for step-by-step instructions
3. Enable debug logging: `$env:TF_LOG="DEBUG"`
4. Check AWS Service Health Dashboard
5. Create an issue on the project GitHub repository
