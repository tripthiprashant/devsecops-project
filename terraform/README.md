# AWS DevSecOps Infrastructure with Terraform

Complete AWS infrastructure implementation with security hardening and disaster recovery automation.

## 🏗️ Architecture Overview

This Terraform project creates a production-ready AWS infrastructure with:

- **Networking**: VPC with public and private subnets across multiple Availability Zones
- **Compute**: EC2 instances (bastion + application servers) with IMDSv2 and EBS encryption
- **Load Balancing**: Application Load Balancer with health checks
- **Security**: Security groups, IAM roles, Secrets Manager, GuardDuty, CloudTrail
- **Monitoring**: CloudWatch logs and alarms, SNS notifications
- **Backup & DR**: AWS Backup with automated backups, isolated recovery VPC
- **CI/CD Integration**: GitHub OIDC for secure deployments

## 📁 Project Structure

```
terraform/
├── versions.tf          # Terraform and provider versions
├── provider.tf          # AWS provider configuration
├── backend.tf           # Remote state configuration (S3)
├── variables.tf         # Variable definitions
├── terraform.tfvars     # Variable values (customize this)
├── main.tf              # Main orchestration file
├── outputs.tf           # Output definitions
└── modules/
    ├── networking/      # VPC, subnets, NAT, routes
    ├── security_groups/ # Security group rules
    ├── iam/             # IAM roles and policies
    ├── compute/         # EC2 instances
    ├── alb/             # Application Load Balancer
    ├── secrets/         # AWS Secrets Manager
    ├── monitoring/      # CloudTrail, CloudWatch, GuardDuty
    ├── backup/          # AWS Backup and recovery VPC
    └── oidc/            # GitHub OIDC provider
```

## 🚀 Prerequisites

### 1. Install Required Tools

**Windows (PowerShell):**
```powershell
# Install Terraform
choco install terraform

# Install AWS CLI v2
msiexec.exe /i https://awscli.amazonaws.com/AWSCLIV2.msi

# Verify installations
terraform version
aws --version
```

**Linux/Mac:**
```bash
# Install Terraform
wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
unzip terraform_1.6.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/

# Install AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
```

### 2. Configure AWS Credentials

```powershell
# Configure AWS CLI with your credentials
aws configure

# Enter your:
# - AWS Access Key ID
# - AWS Secret Access Key
# - Default region (e.g., us-east-1)
# - Output format (json)

# Verify configuration
aws sts get-caller-identity
```

### 3. Create EC2 Key Pair

```powershell
# Using AWS CLI
aws ec2 create-key-pair --key-name devsecops-key --query 'KeyMaterial' --output text > devsecops-key.pem

# Or via AWS Console:
# EC2 > Key Pairs > Create Key Pair
```

**Save the private key securely:**
```powershell
# Windows - move to .ssh directory
Move-Item devsecops-key.pem $HOME\.ssh\
```

## ⚙️ Configuration

### 1. Update terraform.tfvars

Edit `terraform.tfvars` with your specific values:

```hcl
# REQUIRED CHANGES:
key_name            = "devsecops-key"           # Your EC2 key pair name
sns_email_endpoints = ["your-email@example.com"] # Your email for alerts

# RECOMMENDED CHANGES:
aws_region          = "us-east-1"               # Your preferred region
allowed_ssh_cidr    = ["YOUR_IP/32"]           # Restrict SSH access

# OPTIONAL CHANGES (for GitHub Actions):
enable_github_oidc = true
github_org         = "your-github-org"
github_repo        = "your-repo-name"
```

### 2. Review Other Configuration Files

- **provider.tf**: AWS provider settings and default tags
- **backend.tf**: Uncomment to use S3 remote state (recommended for production)
- **variables.tf**: All available configuration options

## 🎯 Deployment Steps

### Step 1: Initialize Terraform

```powershell
cd terraform
terraform init
```

This will:
- Download required providers (AWS, random, TLS)
- Initialize the backend
- Prepare modules

### Step 2: Format and Validate

```powershell
# Format all Terraform files
terraform fmt -recursive

# Validate configuration
terraform validate
```

### Step 3: Plan Infrastructure

```powershell
# Generate execution plan
terraform plan

# Save plan to file (optional)
terraform plan -out=tfplan
```

Review the plan carefully to understand what will be created.

### Step 4: Apply Infrastructure

```powershell
# Apply changes
terraform apply

# Or apply saved plan
terraform apply tfplan
```

Type `yes` when prompted to confirm.

**Deployment time: ~10-15 minutes**

### Step 5: Verify Outputs

```powershell
# View all outputs
terraform output

# View specific output
terraform output alb_dns_name
terraform output bastion_public_ip

# View sensitive outputs
terraform output -json secrets_arns
```

## ✅ Post-Deployment Verification

### 1. Confirm SNS Email Subscription

Check your email for SNS subscription confirmation and click the link.

### 2. Access Application

```powershell
# Get ALB DNS name
$alb_dns = terraform output -raw alb_dns_name

# Open in browser
Start-Process "http://$alb_dns"
```

### 3. SSH to Bastion Host

```powershell
# Windows (using PowerShell)
$bastion_ip = terraform output -raw bastion_public_ip
ssh -i $HOME\.ssh\devsecops-key.pem ubuntu@$bastion_ip
```

### 4. SSH to Application Server (via Bastion)

```powershell
# From bastion host
ssh ubuntu@<private-ip-of-app-server>
```

### 5. Verify AWS Resources

Check in AWS Console:
- **EC2**: Instances, Load Balancers, Target Groups
- **VPC**: VPCs, Subnets, Route Tables, NAT Gateways
- **CloudTrail**: Trails and event history
- **GuardDuty**: Detector and findings
- **Secrets Manager**: Secrets
- **AWS Backup**: Backup vaults and plans
- **CloudWatch**: Log groups and alarms

## 🔒 Security Features

### Infrastructure Security
- ✅ IMDSv2 required on all EC2 instances
- ✅ EBS volume encryption enabled
- ✅ Security groups with least privilege rules
- ✅ Bastion host for SSH access
- ✅ Application servers in private subnets
- ✅ Secrets stored in AWS Secrets Manager

### Monitoring & Compliance
- ✅ CloudTrail for API activity logging
- ✅ GuardDuty for threat detection
- ✅ CloudWatch alarms for critical metrics
- ✅ VPC Flow Logs enabled
- ✅ SNS notifications for security events

### Backup & Recovery
- ✅ Automated daily backups
- ✅ 30-day retention policy
- ✅ Isolated recovery VPC
- ✅ S3 versioning enabled
- ✅ Backup vault with encryption

## 🔧 Common Operations

### View Infrastructure State

```powershell
# List all resources
terraform state list

# Show specific resource
terraform state show module.compute.aws_instance.app[0]
```

### Update Infrastructure

```powershell
# Modify terraform.tfvars or module files
# Then run:
terraform plan
terraform apply
```

### Destroy Test Resources

```powershell
# Destroy specific resources (careful!)
terraform destroy -target=module.compute.aws_instance.app[0]

# Destroy everything (use with extreme caution)
terraform destroy
```

### Backup State File

```powershell
# Local state backup
Copy-Item terraform.tfstate terraform.tfstate.backup

# For S3 backend, versioning is automatic
```

## 🐛 Troubleshooting

### Issue: "Insufficient Instance Capacity"

**Solution**: Change `instance_type` or availability zones in `terraform.tfvars`

### Issue: "Key pair does not exist"

**Solution**: 
```powershell
# Verify key pair exists
aws ec2 describe-key-pairs --key-names devsecops-key

# Create if missing
aws ec2 create-key-pair --key-name devsecops-key
```

### Issue: "ALB health checks failing"

**Solution**:
1. Check security group rules allow traffic from ALB to instances
2. Verify application is running on correct port
3. Check instance user data logs: `/var/log/user-data.log`

### Issue: "Cannot SSH to bastion"

**Solution**:
```powershell
# Verify security group allows your IP
# Update terraform.tfvars:
allowed_ssh_cidr = ["YOUR_CURRENT_IP/32"]
terraform apply
```

### Issue: Terraform state locked

**Solution**:
```powershell
# If using S3 backend with DynamoDB locking
terraform force-unlock <lock-id>
```

## 📊 Cost Optimization

**Estimated Monthly Cost (us-east-1):**
- VPC, Subnets, IGW: Free
- NAT Gateway: ~$32/month
- EC2 t3.micro (3 instances): ~$30/month
- ALB: ~$22/month
- CloudTrail: ~$2/month
- GuardDuty: ~$4/month (varies by usage)
- **Total: ~$90-100/month**

**Cost Saving Options:**
```hcl
# In terraform.tfvars:
single_nat_gateway = true        # Use 1 NAT instead of 2
app_instance_count = 1           # Reduce number of instances
enable_guardduty   = false       # Disable for dev environments
```

## 🧪 Testing & Validation

### Infrastructure Testing

```powershell
# Install Checkov for security scanning
pip install checkov

# Run security scan
checkov -d terraform/

# Terraform compliance testing
terraform plan -out=tfplan
terraform show -json tfplan > tfplan.json
```

### Application Testing

```powershell
# Test ALB endpoint
$alb_dns = terraform output -raw alb_dns_name
Invoke-WebRequest -Uri "http://$alb_dns" -UseBasicParsing

# Test health check
Invoke-WebRequest -Uri "http://$alb_dns/health" -UseBasicParsing
```

## 📚 Additional Resources

- [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
- [AWS Security Best Practices](https://docs.aws.amazon.com/security/)
- [Terraform Best Practices](https://www.terraform-best-practices.com/)

## 🤝 Contributing

1. Create feature branch
2. Make changes
3. Run `terraform fmt` and `terraform validate`
4. Test changes in dev environment
5. Submit pull request

## 📝 License

This project is provided as-is for educational purposes.

## 🆘 Support

For issues and questions:
1. Check troubleshooting section above
2. Review AWS CloudWatch logs
3. Check CloudTrail for API errors
4. Review Terraform state: `terraform state list`

---

**⚠️ Important Notes:**
- Always review `terraform plan` before applying
- Never commit `terraform.tfvars` with sensitive data to Git
- Use `.gitignore` to exclude state files and credentials
- Enable S3 backend for team collaboration
- Regularly backup state files
- Review costs in AWS Cost Explorer
