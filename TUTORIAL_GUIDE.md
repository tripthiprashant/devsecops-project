# AWS DevSecOps Infrastructure - Complete Video Tutorial Guide

## 🎥 Video Tutorial Structure

This comprehensive guide outlines the complete video tutorial for building AWS infrastructure with Terraform.

---

## **CHAPTER 1: AWS Account and Prerequisites (15 minutes)**

### Part 1.1: AWS Account Setup
**Screen Recording: AWS Console**

✅ **What to show:**
1. Navigate to AWS Console (console.aws.amazon.com)
2. Verify account is active
3. Check billing dashboard
4. Enable MFA for root account (Security best practice)

✅ **Narration Points:**
- "Before we begin building infrastructure, we need an active AWS account"
- "Always enable MFA on your root account for security"
- "Be aware that this tutorial will create resources that cost approximately $3-5 per day"

### Part 1.2: IAM User Creation
**Screen Recording: AWS IAM Console**

✅ **What to show:**
1. Navigate to IAM → Users
2. Click "Create User"
3. Set username: `terraform-admin`
4. Select "Programmatic access" and "Console access"
5. Attach policy: `AdministratorAccess` (for learning - use limited permissions in production)
6. Download credentials CSV
7. Configure MFA for IAM user

✅ **Narration Points:**
- "Never use root account for daily operations"
- "In production, use principle of least privilege"
- "Save these credentials securely - we'll need them for AWS CLI"

### Part 1.3: AWS CLI Installation
**Screen Recording: Windows PowerShell + Browser**

✅ **What to show (Windows):**
```powershell
# Download AWS CLI v2 installer
# Show browser downloading: https://awscli.amazonaws.com/AWSCLIV2.msi

# Install using MSI installer
msiexec.exe /i AWSCLIV2.msi /qn

# Verify installation
aws --version

# Configure AWS CLI
aws configure
# Enter:
# - AWS Access Key ID: [from IAM user]
# - AWS Secret Access Key: [from IAM user]
# - Default region: us-east-1
# - Default output format: json

# Test configuration
aws sts get-caller-identity
```

✅ **Narration Points:**
- "AWS CLI allows us to manage AWS from command line"
- "These credentials are stored in ~/.aws/credentials"
- "Never commit these credentials to Git"

### Part 1.4: Terraform Installation
**Screen Recording: PowerShell**

✅ **What to show (Windows):**
```powershell
# Option 1: Using Chocolatey
choco install terraform

# Option 2: Manual installation
# 1. Download from terraform.io
# 2. Extract to C:\terraform
# 3. Add to PATH environment variable

# Verify installation
terraform version

# Should show: Terraform v1.6.0 or higher
```

✅ **Narration Points:**
- "Terraform is an Infrastructure as Code tool"
- "We'll use it to define and deploy our AWS resources"
- "Version 1.0 or higher is required for this project"

### Part 1.5: EC2 Key Pair Creation
**Screen Recording: AWS Console**

✅ **What to show:**
1. Navigate to EC2 → Key Pairs
2. Click "Create key pair"
3. Name: `devsecops-key`
4. Type: RSA
5. Format: .pem (for Windows/Linux) or .ppk (for PuTTY)
6. Download key pair
7. Move to `.ssh` directory

```powershell
# Move key pair to .ssh directory
New-Item -ItemType Directory -Force -Path $HOME\.ssh
Move-Item devsecops-key.pem $HOME\.ssh\

# Set permissions (important for SSH)
icacls "$HOME\.ssh\devsecops-key.pem" /inheritance:r
icacls "$HOME\.ssh\devsecops-key.pem" /grant:r "$($env:USERNAME):R"
```

✅ **Narration Points:**
- "SSH key pairs allow secure access to EC2 instances"
- "Keep private key secure - anyone with this can access your servers"
- "We'll use this key to SSH into bastion and application servers"

---

## **CHAPTER 2: Terraform Project Setup (20 minutes)**

### Part 2.1: Create Project Structure
**Screen Recording: PowerShell + VS Code**

✅ **What to show:**
```powershell
# Create project directory
cd $HOME\Desktop
mkdir devsecops_project
cd devsecops_project

# Create Terraform directory structure
mkdir terraform
cd terraform

# Create module directories
mkdir modules\networking
mkdir modules\security_groups
mkdir modules\iam
mkdir modules\compute
mkdir modules\alb
mkdir modules\secrets
mkdir modules\monitoring
mkdir modules\backup
mkdir modules\oidc

# Verify structure
tree /F
```

✅ **Narration Points:**
- "Organized structure makes code maintainable"
- "Each module handles a specific infrastructure component"
- "This modular approach is a Terraform best practice"

### Part 2.2: Create Root Configuration Files
**Screen Recording: VS Code**

✅ **What to show:**
Create and explain each file:

**versions.tf**
```hcl
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
```

✅ **Narration Points:**
- "versions.tf locks provider versions for consistency"
- "~> 5.0 means any 5.x version"
- "This prevents breaking changes from automatic updates"

**provider.tf**
```hcl
provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
    }
  }
}
```

✅ **Narration Points:**
- "Provider configures AWS connection"
- "default_tags automatically tag all resources"
- "Tags help with cost tracking and resource management"

**variables.tf** (show excerpt)
```hcl
variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}
```

✅ **Narration Points:**
- "Variables make our code reusable"
- "Description explains variable purpose"
- "Type ensures correct value format"

**terraform.tfvars** (show and edit)
```hcl
aws_region   = "us-east-1"
environment  = "dev"
project_name = "devsecops-demo"

# CUSTOMIZE THESE VALUES
key_name             = "devsecops-key"
sns_email_endpoints  = ["your-email@example.com"]
allowed_ssh_cidr     = ["0.0.0.0/0"]  # Change to your IP
```

✅ **Narration Points:**
- "terraform.tfvars contains actual values"
- "Change key_name to your EC2 key pair name"
- "Add your email for CloudWatch alarms"
- "Restrict SSH access to your IP in production"

---

## **CHAPTER 3: VPC and Networking (25 minutes)**

### Part 3.1: Networking Module Explanation
**Screen Recording: VS Code + Architecture Diagram**

✅ **What to show:**
Draw/show architecture diagram with:
- VPC (10.0.0.0/16)
- 2 Public Subnets (10.0.1.0/24, 10.0.2.0/24)
- 2 Private Subnets (10.0.11.0/24, 10.0.12.0/24)
- Internet Gateway
- NAT Gateway
- Route Tables

✅ **Narration Points:**
- "VPC is your isolated network in AWS"
- "Public subnets have direct internet access via IGW"
- "Private subnets use NAT gateway for outbound internet"
- "Multi-AZ design provides high availability"

### Part 3.2: Create Networking Module
**Screen Recording: VS Code**

✅ **What to show:**
Create `modules/networking/main.tf`:

**VPC Resource:**
```hcl
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.project_name}-${var.environment}-vpc"
  }
}
```

✅ **Narration Points:**
- "CIDR block defines IP address range"
- "enable_dns_hostnames is required for public instances"
- "Tags help identify resources in AWS console"

**Public Subnets:**
```hcl
resource "aws_subnet" "public" {
  count                   = length(var.public_subnet_cidrs)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-${var.environment}-public-subnet-${count.index + 1}"
    Type = "Public"
  }
}
```

✅ **Narration Points:**
- "count creates multiple subnets from list"
- "map_public_ip_on_launch assigns public IPs automatically"
- "Each subnet is in different availability zone"

**Internet Gateway:**
```hcl
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-${var.environment}-igw"
  }
}
```

✅ **Narration Points:**
- "IGW enables internet access for public subnets"
- "Required for bastion host and load balancer"

**NAT Gateway:**
```hcl
resource "aws_eip" "nat" {
  count  = var.single_nat_gateway ? 1 : length(var.public_subnet_cidrs)
  domain = "vpc"

  depends_on = [aws_internet_gateway.main]
}

resource "aws_nat_gateway" "main" {
  count         = var.single_nat_gateway ? 1 : length(var.public_subnet_cidrs)
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id

  tags = {
    Name = "${var.project_name}-${var.environment}-nat-${count.index + 1}"
  }
}
```

✅ **Narration Points:**
- "NAT gateway allows private instances internet access"
- "single_nat_gateway=true saves costs in dev"
- "Production should use one NAT per AZ for HA"
- "Elastic IP provides static address for NAT"

**Route Tables:**
```hcl
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  count          = length(var.public_subnet_cidrs)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}
```

✅ **Narration Points:**
- "Route table controls traffic routing"
- "0.0.0.0/0 route sends all traffic to IGW"
- "Association connects route table to subnets"

### Part 3.3: Create Module Files
**Screen Recording: VS Code**

**modules/networking/variables.tf**
**modules/networking/outputs.tf**

✅ **Narration Points:**
- "Variables define module inputs"
- "Outputs expose values to other modules"
- "This enables module reusability"

### Part 3.4: Call Networking Module from Main
**Screen Recording: VS Code**

Edit `main.tf`:
```hcl
module "networking" {
  source = "./modules/networking"

  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
  enable_nat_gateway   = var.enable_nat_gateway
  single_nat_gateway   = var.single_nat_gateway
}
```

✅ **Narration Points:**
- "Module block calls our networking module"
- "Source points to module directory"
- "We pass variables from root to module"

### Part 3.5: Deploy and Verify Networking
**Screen Recording: PowerShell + AWS Console**

✅ **What to show:**
```powershell
cd terraform

# Initialize Terraform
terraform init

# Format code
terraform fmt -recursive

# Validate configuration
terraform validate

# Plan networking resources
terraform plan -target=module.networking

# Apply networking only
terraform apply -target=module.networking
```

Then switch to AWS Console:
1. Navigate to VPC Dashboard
2. Show VPC created
3. Show Subnets (public and private)
4. Show Internet Gateway
5. Show NAT Gateway
6. Show Route Tables and routes
7. Show VPC Flow Logs

✅ **Narration Points:**
- "terraform init downloads providers and modules"
- "terraform plan shows what will be created"
- "Always review plan before applying"
- "Apply creates actual AWS resources"
- "Let's verify everything in AWS Console"

---

## **CHAPTER 4: EC2 Instance Creation (30 minutes)**

### Part 4.1: Security Groups Module
**Screen Recording: VS Code**

✅ **What to show:**
Create `modules/security_groups/main.tf`:

**Bastion Security Group:**
```hcl
resource "aws_security_group" "bastion" {
  name_prefix = "${var.project_name}-${var.environment}-bastion-"
  description = "Security group for bastion host"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-${var.environment}-bastion-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "bastion_ssh" {
  security_group_id = aws_security_group.bastion.id
  description       = "Allow SSH from allowed CIDR"
  
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
  cidr_ipv4   = var.allowed_ssh_cidr[0]
}
```

✅ **Narration Points:**
- "Security groups are virtual firewalls"
- "Bastion only allows SSH on port 22"
- "Restrict allowed_ssh_cidr to your IP in production"

### Part 4.2: IAM Module
**Screen Recording: VS Code**

✅ **What to show:**
Create `modules/iam/main.tf`:

**EC2 Role:**
```hcl
resource "aws_iam_role" "ec2" {
  name_prefix = "${var.project_name}-${var.environment}-ec2-"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2" {
  name_prefix = "${var.project_name}-${var.environment}-ec2-"
  role        = aws_iam_role.ec2.name
}
```

✅ **Narration Points:**
- "IAM role grants permissions to EC2 instances"
- "SSM policy enables Systems Manager access"
- "Instance profile attaches role to EC2"
- "This is least privilege access principle"

### Part 4.3: Compute Module - Bastion Host
**Screen Recording: VS Code**

✅ **What to show:**
Create `modules/compute/main.tf`:

**AMI Data Source:**
```hcl
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]  # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}
```

✅ **Narration Points:**
- "Data source finds latest Ubuntu 22.04 AMI"
- "Canonical is official Ubuntu publisher"
- "Always use latest AMI for security patches"

**Bastion Instance:**
```hcl
resource "aws_instance" "bastion" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.bastion_instance_type
  key_name               = var.key_name
  subnet_id              = var.public_subnet_ids[0]
  vpc_security_group_ids = [var.bastion_sg_id]
  iam_instance_profile   = var.iam_instance_profile_name

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"  # IMDSv2
    http_put_response_hop_limit = 1
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
    volume_size = 20
  }

  user_data = base64encode(templatefile("${path.module}/user-data-bastion.sh", {
    hostname = "${var.project_name}-${var.environment}-bastion"
  }))

  tags = {
    Name = "${var.project_name}-${var.environment}-bastion"
  }
}
```

✅ **Narration Points (explain each attribute):**
- "ami: Operating system image"
- "instance_type: t3.micro is free tier eligible"
- "key_name: SSH key pair for access"
- "subnet_id: Bastion goes in public subnet"
- "vpc_security_group_ids: Firewall rules"
- "iam_instance_profile: IAM permissions"
- "metadata_options.http_tokens=required: Forces IMDSv2 (security best practice)"
- "root_block_device.encrypted=true: Encrypts EBS volume"
- "user_data: Script that runs on first boot"

**Elastic IP for Bastion:**
```hcl
resource "aws_eip" "bastion" {
  domain   = "vpc"
  instance = aws_instance.bastion[0].id

  tags = {
    Name = "${var.project_name}-${var.environment}-bastion-eip"
  }
}
```

✅ **Narration Points:**
- "Elastic IP provides static public IP"
- "Survives instance stops and starts"
- "Important for SSH access consistency"

### Part 4.4: User Data Scripts
**Screen Recording: VS Code**

**modules/compute/user-data-bastion.sh:**
```bash
#!/bin/bash
set -e

apt-get update
apt-get upgrade -y

hostnamectl set-hostname ${hostname}

# Install AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install

# SSH hardening
cat >> /etc/ssh/sshd_config <<EOF
PermitRootLogin no
PasswordAuthentication no
MaxAuthTries 3
EOF

systemctl restart sshd
```

✅ **Narration Points:**
- "User data runs on instance first boot"
- "Updates packages for security"
- "Installs AWS CLI for management"
- "Hardens SSH configuration"

### Part 4.5: Application Servers
**Screen Recording: VS Code**

**Application Instances:**
```hcl
resource "aws_instance" "app" {
  count = var.app_instance_count

  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = element(var.private_subnet_ids, count.index)
  vpc_security_group_ids = [var.app_sg_id]
  iam_instance_profile   = var.iam_instance_profile_name

  metadata_options {
    http_tokens = "required"  # IMDSv2
  }

  root_block_device {
    encrypted = true
  }

  user_data = base64encode(templatefile("${path.module}/user-data-app.sh", {
    hostname = "${var.project_name}-${var.environment}-app-${count.index + 1}"
    app_port = var.app_port
  }))

  tags = {
    Name   = "${var.project_name}-${var.environment}-app-${count.index + 1}"
    Backup = "true"  # For AWS Backup selection
  }
}
```

✅ **Narration Points:**
- "count creates 2 application servers"
- "element() distributes across private subnets"
- "app_sg_id allows traffic from ALB only"
- "Backup=true tag triggers automated backups"

**Application User Data:**
```bash
#!/bin/bash
apt-get update
apt-get install -y nginx

cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<body style="text-align:center; padding:50px;">
    <h1>🚀 DevSecOps Infrastructure</h1>
    <p>Server: ${hostname}</p>
    <p>Status: ✅ Running</p>
</body>
</html>
EOF

systemctl restart nginx
```

✅ **Narration Points:**
- "Installs Nginx web server"
- "Creates simple HTML page"
- "Shows which server is responding"

### Part 4.6: Deploy EC2 Instances
**Screen Recording: PowerShell + AWS Console**

```powershell
# Add security groups and IAM modules to main.tf first
terraform init

# Plan all resources
terraform plan

# Apply
terraform apply
```

Then show AWS Console:
1. EC2 Dashboard → Instances
2. Show bastion host in public subnet with public IP
3. Show app servers in private subnets with private IPs only
4. Click on instance → Security tab → Show IMDSv2 enabled
5. Storage tab → Show encrypted EBS volumes
6. IAM role attached
7. User data script

✅ **Narration Points:**
- "Three instances created successfully"
- "Bastion has public IP, apps have only private IPs"
- "All instances have encrypted volumes"
- "IMDSv2 is enforced for security"

### Part 4.7: SSH Access Testing
**Screen Recording: PowerShell**

```powershell
# Get bastion IP
$bastion_ip = terraform output -raw bastion_public_ip

# SSH to bastion
ssh -i $HOME\.ssh\devsecops-key.pem ubuntu@$bastion_ip

# From bastion, SSH to app server
ssh ubuntu@<app-private-ip>

# Check hostname
hostname

# Check Nginx
curl localhost:80

# Exit
exit
```

✅ **Narration Points:**
- "Successfully connected to bastion"
- "From bastion, we can reach private instances"
- "This is the bastion host pattern"
- "Application servers are not directly accessible from internet"

---

## **CHAPTER 5: Security Configuration (25 minutes)**

### Part 5.1: Security Best Practices Overview
**Screen Recording: Presentation slide or diagram**

✅ **Topics to cover:**
1. **Least Privilege Access**
   - IAM roles with minimum required permissions
   - Security groups with specific rules
   
2. **Defense in Depth**
   - Bastion host as single entry point
   - Private subnets for application servers
   - Security groups at multiple layers

3. **Data Protection**
   - EBS encryption at rest
   - Secrets Manager for sensitive data
   - TLS in transit (ALB HTTPS)

4. **Monitoring & Detection**
   - CloudTrail for API logging
   - GuardDuty for threat detection
   - CloudWatch for metrics

### Part 5.2: Secrets Manager Module
**Screen Recording: VS Code**

**modules/secrets/main.tf:**
```hcl
resource "random_password" "db_password" {
  length  = 16
  special = true
}

resource "aws_secretsmanager_secret" "db_credentials" {
  name_prefix             = "${var.project_name}/${var.environment}/db-credentials-"
  recovery_window_in_days = 7
}

resource "aws_secretsmanager_secret_version" "db_credentials" {
  secret_id = aws_secretsmanager_secret.db_credentials.id
  secret_string = jsonencode({
    username = "admin"
    password = random_password.db_password.result
    engine   = "postgres"
    host     = "localhost"
    port     = 5432
  })
}
```

✅ **Narration Points:**
- "Never hardcode credentials in code"
- "Secrets Manager encrypts and rotates secrets"
- "Applications retrieve secrets at runtime"
- "7-day recovery window prevents accidental deletion"

### Part 5.3: Verify Security in AWS Console
**Screen Recording: AWS Console**

✅ **What to show:**

**IAM:**
1. IAM → Roles → Show EC2 role
2. Show attached policies (SSM, CloudWatch)
3. Trust relationships → EC2 service

**Security Groups:**
1. EC2 → Security Groups
2. Show bastion SG (SSH from internet)
3. Show app SG (SSH from bastion, HTTP from ALB)
4. Show ALB SG (HTTP/HTTPS from internet)

**Secrets Manager:**
1. Secrets Manager → Secrets
2. Show created secrets
3. Click secret → Show encrypted value
4. Retrieve secret value

**IMDSv2 Verification:**
```powershell
# SSH to bastion
ssh -i ~/.ssh/devsecops-key.pem ubuntu@<bastion-ip>

# Try IMDSv1 (should fail)
curl http://169.254.169.254/latest/meta-data/

# Use IMDSv2 (should work)
TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
curl -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id
```

✅ **Narration Points:**
- "IMDSv1 is blocked - this is security hardening"
- "IMDSv2 requires token for metadata access"
- "Prevents SSRF attacks on instance metadata"

---

## **CHAPTER 6: Application Load Balancer (20 minutes)**

### Part 6.1: ALB Architecture Explanation
**Screen Recording: Architecture diagram**

✅ **Show diagram with:**
- Internet → ALB (public subnets)
- ALB → Target Group → App Servers (private subnets)
- Health checks
- Multi-AZ distribution

✅ **Narration Points:**
- "ALB distributes traffic across instances"
- "Health checks ensure traffic goes to healthy instances"
- "ALB provides high availability"
- "ALB is in public subnets, apps in private"

### Part 6.2: Create ALB Module
**Screen Recording: VS Code**

**modules/alb/main.tf:**

**Application Load Balancer:**
```hcl
resource "aws_lb" "main" {
  name_prefix        = "${var.project_name}-"
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnet_ids

  enable_deletion_protection = false
  enable_http2              = true

  tags = {
    Name = "${var.project_name}-${var.environment}-alb"
  }
}
```

✅ **Narration Points:**
- "load_balancer_type=application for HTTP/HTTPS"
- "subnets: ALB spans multiple AZs"
- "enable_http2 for better performance"

**Target Group:**
```hcl
resource "aws_lb_target_group" "app" {
  port     = var.app_port
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    enabled             = true
    path                = var.health_check_path
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200-299"
  }
}
```

✅ **Narration Points:**
- "Target group groups backend instances"
- "Health check verifies instance health"
- "interval=30s checks every 30 seconds"
- "healthy_threshold=2: 2 successful checks = healthy"
- "matcher=200-299: HTTP 200 OK is healthy"

**Target Group Attachments:**
```hcl
resource "aws_lb_target_group_attachment" "app" {
  count            = length(var.app_instance_ids)
  target_group_arn = aws_lb_target_group.app.arn
  target_id        = var.app_instance_ids[count.index]
  port             = var.app_port
}
```

✅ **Narration Points:**
- "Registers each app instance with target group"
- "ALB will start sending traffic after health checks pass"

**Listener:**
```hcl
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}
```

✅ **Narration Points:**
- "Listener accepts traffic on port 80"
- "Forwards to target group"
- "In production, add HTTPS listener with SSL certificate"

### Part 6.3: Deploy ALB
**Screen Recording: PowerShell**

```powershell
terraform plan
terraform apply
```

### Part 6.4: Verify ALB in AWS Console
**Screen Recording: AWS Console**

✅ **What to show:**

**Load Balancers:**
1. EC2 → Load Balancers
2. Show ALB details:
   - DNS name
   - State: Active
   - Subnets (both AZs)
   - Security group

**Target Groups:**
1. EC2 → Target Groups
2. Show target group
3. Targets tab → Show registered instances
4. Health status checks:
   - Initial: initializing
   - After ~1 minute: healthy

**Health Checks:**
1. Show health check configuration
2. Explain each parameter
3. Show health check path response

✅ **Narration Points:**
- "Wait for instances to become healthy"
- "This takes about 1-2 minutes"
- "ALB is checking /health endpoint"

### Part 6.5: Test Application Access
**Screen Recording: PowerShell + Browser**

```powershell
# Get ALB DNS name
terraform output alb_dns_name

# Test with curl
$alb_dns = terraform output -raw alb_dns_name
Invoke-WebRequest -Uri "http://$alb_dns"

# Multiple requests to see load balancing
for ($i=1; $i -le 5; $i++) {
    curl "http://$alb_dns"
}
```

✅ **Then open browser:**
- Navigate to ALB DNS name
- Refresh multiple times
- Show different server hostnames responding
- Demonstrate load balancing in action

✅ **Narration Points:**
- "Application is now accessible via ALB"
- "Refreshing shows different servers responding"
- "Traffic is being distributed across instances"
- "If one instance fails, ALB routes to healthy instances"

---

## **CHAPTER 7: Monitoring and Security (30 minutes)**

### Part 7.1: Monitoring Architecture
**Screen Recording: Architecture diagram**

✅ **Show monitoring flow:**
- AWS API calls → CloudTrail → S3 + CloudWatch Logs
- Instance metrics → CloudWatch Metrics
- Alarms → SNS → Email
- Threat detection → GuardDuty → Findings

### Part 7.2: CloudTrail Module
**Screen Recording: VS Code**

**S3 Bucket for CloudTrail:**
```hcl
resource "aws_s3_bucket" "cloudtrail" {
  bucket = "${var.project_name}-${var.environment}-cloudtrail-${data.aws_caller_identity.current.account_id}"
}

resource "aws_s3_bucket_versioning" "cloudtrail" {
  bucket = aws_s3_bucket.cloudtrail.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "cloudtrail" {
  bucket = aws_s3_bucket.cloudtrail.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
```

✅ **Narration Points:**
- "CloudTrail logs all AWS API calls"
- "S3 bucket stores log files"
- "Versioning prevents accidental deletion"
- "Encryption protects logs at rest"

**CloudTrail:**
```hcl
resource "aws_cloudtrail" "main" {
  name                          = "${var.project_name}-${var.environment}-trail"
  s3_bucket_name                = aws_s3_bucket.cloudtrail.id
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_log_file_validation    = true
  
  cloud_watch_logs_group_arn = "${aws_cloudwatch_log_group.cloudtrail.arn}:*"
  cloud_watch_logs_role_arn  = var.cloudtrail_role_arn
}
```

✅ **Narration Points:**
- "is_multi_region_trail=true captures all regions"
- "enable_log_file_validation ensures log integrity"
- "CloudWatch Logs integration for real-time monitoring"

### Part 7.3: GuardDuty
**Screen Recording: VS Code**

```hcl
resource "aws_guardduty_detector" "main" {
  enable = true

  datasources {
    s3_logs {
      enable = true
    }
    malware_protection {
      scan_ec2_instance_with_findings {
        ebs_volumes {
          enable = true
        }
      }
    }
  }
}
```

✅ **Narration Points:**
- "GuardDuty analyzes VPC Flow Logs, DNS logs, CloudTrail"
- "Detects threats like compromised instances"
- "Malware protection scans EBS volumes"
- "Findings appear in GuardDuty console"

### Part 7.4: SNS Topic and CloudWatch Alarms
**Screen Recording: VS Code**

**SNS Topic:**
```hcl
resource "aws_sns_topic" "alarms" {
  name_prefix = "${var.project_name}-${var.environment}-alarms-"
}

resource "aws_sns_topic_subscription" "alarm_email" {
  count     = length(var.sns_email_endpoints)
  topic_arn = aws_sns_topic.alarms.arn
  protocol  = "email"
  endpoint  = var.sns_email_endpoints[count.index]
}
```

**CloudWatch Alarm - High CPU:**
```hcl
resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  count               = length(var.app_instance_ids)
  alarm_name          = "${var.project_name}-high-cpu-${count.index}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_actions       = [aws_sns_topic.alarms.arn]

  dimensions = {
    InstanceId = var.app_instance_ids[count.index]
  }
}
```

✅ **Narration Points:**
- "Alarm triggers when CPU > 80% for 10 minutes"
- "evaluation_periods=2, period=300: 2 checks × 5 min"
- "alarm_actions sends notification to SNS"
- "SNS sends email to configured addresses"

### Part 7.5: Deploy Monitoring
**Screen Recording: PowerShell**

```powershell
terraform plan
terraform apply
```

### Part 7.6: Verify Monitoring in AWS Console
**Screen Recording: AWS Console**

✅ **CloudTrail:**
1. Navigate to CloudTrail
2. Show trail configuration
3. Event history → Show recent events
4. Click event → Show JSON details
5. S3 bucket → Show log files

✅ **GuardDuty:**
1. Navigate to GuardDuty
2. Show detector is enabled
3. Findings (might be empty initially)
4. Settings → Data sources

✅ **CloudWatch:**
1. CloudWatch → Log groups
2. Show application log group
3. Show CloudTrail log group
4. Logs Insights → Run sample query

**Sample query:**
```
fields @timestamp, @message
| filter @message like /error/
| sort @timestamp desc
| limit 20
```

✅ **CloudWatch Alarms:**
1. CloudWatch → Alarms
2. Show high CPU alarms (should be OK state)
3. Show alarm configuration
4. Show SNS topic

✅ **SNS:**
1. SNS → Topics
2. Show alarm topic
3. Subscriptions → Show email subscription
4. Status: Pending confirmation

✅ **Email:**
Check inbox for SNS subscription confirmation email and confirm

✅ **Narration Points:**
- "CloudTrail is now logging all API calls"
- "GuardDuty is monitoring for threats"
- "Alarms will notify us of issues"
- "Confirm SNS email subscription to receive alerts"

### Part 7.7: Test Alarm (Optional)
**Screen Recording: EC2 + Email**

```bash
# SSH to app server
ssh -i ~/.ssh/devsecops-key.pem -J ubuntu@<bastion-ip> ubuntu@<app-ip>

# Generate CPU load
sudo apt-get install -y stress
stress --cpu 2 --timeout 600s
```

✅ **Then show:**
- CloudWatch dashboard showing CPU spike
- Alarm transitioning to ALARM state
- Email notification received

---

## **CHAPTER 8: Backup and Disaster Recovery (35 minutes)**

### Part 8.1: Backup Strategy Overview
**Screen Recording: Diagram**

✅ **Cover:**
- Automated daily backups using AWS Backup
- S3 bucket for backup storage
- 30-day retention policy
- Isolated recovery VPC
- Recovery testing process

### Part 8.2: Backup Module - S3 Bucket
**Screen Recording: VS Code**

```hcl
resource "aws_s3_bucket" "backup" {
  bucket = "${var.project_name}-${var.environment}-backup-${data.aws_caller_identity.current.account_id}"
}

resource "aws_s3_bucket_versioning" "backup" {
  bucket = aws_s3_bucket.backup.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "backup" {
  bucket = aws_s3_bucket.backup.id

  rule {
    id     = "archive-old-backups"
    status = "Enabled"

    transition {
      days          = 90
      storage_class = "GLACIER"
    }

    expiration {
      days = var.backup_retention_days
    }
  }
}
```

✅ **Narration Points:**
- "S3 bucket stores backup copies"
- "Versioning protects against accidental deletion"
- "Lifecycle moves old backups to Glacier for cost savings"
- "Expiration automatically deletes after retention period"

### Part 8.3: AWS Backup Configuration
**Screen Recording: VS Code**

**Backup Vault:**
```hcl
resource "aws_backup_vault" "main" {
  name = "${var.project_name}-${var.environment}-vault"
}
```

**Backup Plan:**
```hcl
resource "aws_backup_plan" "main" {
  name = "${var.project_name}-${var.environment}-plan"

  rule {
    rule_name         = "daily_backup"
    target_vault_name = aws_backup_vault.main.name
    schedule          = "cron(0 2 * * ? *)"  # 2 AM UTC daily

    lifecycle {
      delete_after = var.backup_retention_days
    }
  }
}
```

**Backup Selection:**
```hcl
resource "aws_backup_selection" "ec2" {
  name         = "${var.project_name}-ec2-selection"
  plan_id      = aws_backup_plan.main.id
  iam_role_arn = var.backup_role_arn

  selection_tag {
    type  = "STRINGEQUALS"
    key   = "Backup"
    value = "true"
  }
}
```

✅ **Narration Points:**
- "Backup plan defines schedule and retention"
- "cron(0 2 * * ? *) runs daily at 2 AM UTC"
- "Selection uses tags to choose resources"
- "Any resource with Backup=true gets backed up"

### Part 8.4: Recovery VPC
**Screen Recording: VS Code**

```hcl
resource "aws_vpc" "recovery" {
  cidr_block = "10.100.0.0/16"
  
  tags = {
    Name = "${var.project_name}-recovery-vpc"
    Type = "Recovery"
  }
}

resource "aws_subnet" "recovery" {
  vpc_id     = aws_vpc.recovery.id
  cidr_block = "10.100.1.0/24"
}

resource "aws_internet_gateway" "recovery" {
  vpc_id = aws_vpc.recovery.id
}

resource "aws_security_group" "recovery" {
  vpc_id = aws_vpc.recovery.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
```

✅ **Narration Points:**
- "Recovery VPC is isolated from production"
- "Used for testing restores without affecting production"
- "Different CIDR range (10.100.0.0/16)"
- "In real DR, this might be in different region"

### Part 8.5: Deploy Backup Infrastructure
**Screen Recording: PowerShell**

```powershell
terraform plan
terraform apply
```

### Part 8.6: Verify Backup Configuration
**Screen Recording: AWS Console**

✅ **AWS Backup:**
1. AWS Backup → Backup vaults
2. Show backup vault
3. Backup plans → Show plan
4. Click plan → Show rules (schedule, retention)
5. Protected resources → Show tagged EC2 instances

✅ **S3 Backup Bucket:**
1. S3 → Buckets
2. Show backup bucket
3. Properties → Show versioning enabled
4. Management → Show lifecycle rules

✅ **Recovery VPC:**
1. VPC Dashboard
2. Show recovery VPC
3. Show recovery subnet
4. Show recovery security group

✅ **Narration Points:**
- "Backup plan is active"
- "First backup will run tonight at 2 AM UTC"
- "Resources tagged with Backup=true will be backed up"
- "Recovery VPC is ready for restore testing"

### Part 8.7: Trigger Manual Backup
**Screen Recording: AWS Console**

✅ **What to show:**
1. AWS Backup → Protected resources
2. Select an EC2 instance
3. Click "Create on-demand backup"
4. Select backup vault
5. IAM role: Select backup role
6. Retention: Keep existing
7. Create backup

✅ **Monitor backup:**
- Jobs → Backup jobs
- Show job in progress
- Wait for completion (~5-10 minutes for small instance)
- Show completed backup in vault

✅ **Narration Points:**
- "On-demand backup for immediate protection"
- "Scheduled backups run automatically"
- "Backups include EBS volumes and configurations"

### Part 8.8: Restore EC2 Instance to Recovery VPC
**Screen Recording: AWS Console**

✅ **What to show:**

**Step 1: Initiate Restore**
1. AWS Backup → Backup vaults → Select vault
2. Backups → Select latest backup
3. Click "Restore"
4. Restore configuration:
   - Instance type: Same as original
   - VPC: Select recovery VPC
   - Subnet: Select recovery subnet
   - Security groups: Select recovery SG
   - Shutdown behavior: Stop
   - IAM role: Select EC2 role

**Step 2: Monitor Restore**
1. Jobs → Restore jobs
2. Show restore in progress
3. Wait for completion (~10 minutes)

**Step 3: Verify Restored Instance**
1. EC2 → Instances
2. Show restored instance in recovery VPC
3. Note different VPC and subnet
4. Assign Elastic IP (if needed for testing)
5. SSH to restored instance

```powershell
# SSH to restored instance
ssh -i ~/.ssh/devsecops-key.pem ubuntu@<restored-instance-ip>

# Verify data
hostname
df -h
cat /var/www/html/index.html
curl localhost
```

✅ **Narration Points:**
- "Successfully restored from backup"
- "Instance is running in isolated recovery VPC"
- "All data and configuration preserved"
- "Recovery VPC prevents interference with production"
- "In real disaster, we'd verify data integrity thoroughly"

### Part 8.9: Cleanup Restored Instance
**Screen Recording: AWS Console**

```
1. Stop restored instance
2. (Optional) Take snapshot for records
3. Terminate restored instance
4. Release any Elastic IPs
```

✅ **Narration Points:**
- "Restore test successful"
- "In real disaster recovery, we'd promote this to production"
- "Regular restore testing validates backup integrity"

---

## **CHAPTER 9: GitHub OIDC (15 minutes)**

### Part 9.1: OIDC Authentication Explanation
**Screen Recording: Diagram**

✅ **Show flow:**
```
GitHub Actions → AWS STS (via OIDC) → Temporary Credentials → AWS API
```

✅ **Narration Points:**
- "OIDC eliminates need for long-term credentials"
- "GitHub Actions gets temporary AWS credentials"
- "More secure than storing AWS keys in GitHub secrets"
- "Credentials automatically expire"

### Part 9.2: OIDC Module
**Screen Recording: VS Code**

**OIDC Provider:**
```hcl
resource "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = ["sts.amazonaws.com"]

  thumbprint_list = [
    "6938fd4d98bab03faadb97b34396831e3780aea1"
  ]
}
```

**IAM Role:**
```hcl
resource "aws_iam_role" "github_actions" {
  name_prefix = "${var.project_name}-github-actions-"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = aws_iam_openid_connect_provider.github.arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringLike = {
          "token.actions.githubusercontent.com:sub" = "repo:${var.github_org}/${var.github_repo}:*"
        }
      }
    }]
  })
}
```

✅ **Narration Points:**
- "OIDC provider trusts GitHub tokens"
- "IAM role trusts OIDC provider"
- "Condition restricts to specific repo"
- "Only your GitHub repo can assume this role"

### Part 9.3: Enable and Deploy OIDC
**Screen Recording: VS Code + PowerShell**

**Edit terraform.tfvars:**
```hcl
enable_github_oidc = true
github_org         = "your-github-username"
github_repo        = "your-repo-name"
```

```powershell
terraform plan
terraform apply
```

### Part 9.4: GitHub Actions Workflow Example
**Screen Recording: VS Code**

Create `.github/workflows/deploy.yml`:
```yaml
name: Deploy to AWS

on:
  push:
    branches: [main]

permissions:
  id-token: write
  contents: read

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Configure AWS Credentials
        uses: aws-actions/configure-aws-credentials@v2
        with:
          role-to-assume: ${{ secrets.AWS_ROLE_ARN }}
          aws-region: us-east-1
      
      - name: Verify AWS Identity
        run: aws sts get-caller-identity
      
      - name: List EC2 Instances
        run: aws ec2 describe-instances --query 'Reservations[*].Instances[*].[InstanceId,State.Name]' --output table
```

✅ **Narration Points:**
- "permissions.id-token=write enables OIDC"
- "configure-aws-credentials action requests temporary credentials"
- "No AWS keys stored in GitHub!"
- "Role ARN from Terraform output"

### Part 9.5: Set GitHub Secrets
**Screen Recording: GitHub**

```powershell
# Get role ARN from Terraform
terraform output github_actions_role_arn
```

Then in GitHub:
1. Repository → Settings → Secrets and variables → Actions
2. New repository secret
3. Name: `AWS_ROLE_ARN`
4. Value: (paste role ARN from Terraform output)
5. Add secret

### Part 9.6: Test GitHub Actions
**Screen Recording: GitHub**

1. Commit and push workflow file
2. Actions tab → Show workflow running
3. Expand job → Show AWS identity
4. Show EC2 list command output
5. Verify success

✅ **Narration Points:**
- "GitHub Actions successfully authenticated to AWS"
- "No static credentials used"
- "Temporary credentials automatically expire"
- "This is production-ready security"

---

## **CHAPTER 10: Terraform Execution and Best Practices (25 minutes)**

### Part 10.1: Terraform Command Reference
**Screen Recording: PowerShell + Text overlay**

✅ **Commands to demonstrate:**

**Formatting:**
```powershell
# Format all files
terraform fmt -recursive

# Check if files are formatted
terraform fmt -check -recursive
```

**Initialization:**
```powershell
# Initialize (first time or after adding modules)
terraform init

# Upgrade providers
terraform init -upgrade
```

**Validation:**
```powershell
# Validate syntax and configuration
terraform validate
```

**Planning:**
```powershell
# Generate execution plan
terraform plan

# Save plan to file
terraform plan -out=tfplan

# Target specific module
terraform plan -target=module.networking
```

**Applying:**
```powershell
# Apply changes (interactive)
terraform apply

# Apply saved plan (non-interactive)
terraform apply tfplan

# Apply with auto-approve (dangerous!)
terraform apply -auto-approve
```

**State Management:**
```powershell
# List all resources in state
terraform state list

# Show specific resource
terraform state show module.compute.aws_instance.app[0]

# Remove resource from state (doesn't delete resource)
terraform state rm module.compute.aws_instance.app[0]

# Move resource in state
terraform state mv aws_instance.old aws_instance.new
```

**Outputs:**
```powershell
# Show all outputs
terraform output

# Show specific output
terraform output alb_dns_name

# Output in JSON format
terraform output -json

# Show sensitive outputs
terraform output -raw secrets_arns
```

**Destruction:**
```powershell
# Destroy specific resource
terraform destroy -target=module.compute.aws_instance.app[0]

# Destroy everything (interactive confirmation)
terraform destroy

# Destroy with auto-approve (very dangerous!)
terraform destroy -auto-approve
```

✅ **Narration Points:**
- "Always run fmt before committing"
- "validate catches syntax errors"
- "plan shows changes before applying"
- "Never use -auto-approve in production"
- "state commands are for advanced troubleshooting"

### Part 10.2: Security Scanning with Checkov
**Screen Recording: PowerShell**

```powershell
# Install Checkov
pip install checkov

# Scan Terraform code
checkov -d terraform/

# Show results
# - Passed checks (green)
# - Failed checks (red)
# - Suppressed checks

# Generate report
checkov -d terraform/ --output json > checkov-report.json
checkov -d terraform/ --output html > checkov-report.html
```

✅ **What to show:**
- Sample passed checks (encryption, IMDSv2)
- Sample failed checks (if any)
- How to fix failed checks
- How to suppress false positives

✅ **Narration Points:**
- "Checkov scans for security issues"
- "Checks for AWS best practices"
- "Should be part of CI/CD pipeline"
- "Fix critical and high severity issues"

### Part 10.3: Terraform Workspace Management
**Screen Recording: PowerShell**

```powershell
# List workspaces
terraform workspace list

# Create new workspace for staging
terraform workspace new staging

# Switch to staging workspace
terraform workspace select staging

# Deploy to staging
terraform apply -var-file=staging.tfvars

# Switch back to default
terraform workspace select default
```

✅ **Narration Points:**
- "Workspaces isolate state files"
- "Useful for multiple environments"
- "Alternative to separate directories"
- "Each workspace has own state"

### Part 10.4: Remote State with S3 Backend
**Screen Recording: AWS Console + VS Code**

**Step 1: Create S3 bucket and DynamoDB table**
```powershell
# Using AWS Console:
# 1. S3 → Create bucket
#    Name: your-terraform-state-bucket
#    Versioning: Enabled
#    Encryption: Enabled
#
# 2. DynamoDB → Create table
#    Name: terraform-state-lock
#    Partition key: LockID (String)
```

**Step 2: Configure backend**
Edit `backend.tf`:
```hcl
terraform {
  backend "s3" {
    bucket         = "your-terraform-state-bucket"
    key            = "devsecops/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}
```

**Step 3: Migrate state**
```powershell
# Initialize with new backend
terraform init -migrate-state

# Confirm migration
terraform state list
```

✅ **Narration Points:**
- "Local state is risky for teams"
- "S3 backend enables collaboration"
- "DynamoDB provides state locking"
- "Prevents concurrent modifications"
- "Encryption protects sensitive data"

### Part 10.5: Common Errors and Solutions
**Screen Recording: PowerShell + Text overlay**

✅ **Show and fix common errors:**

**Error 1: Key pair doesn't exist**
```
Error: InvalidKeyPair.NotFound: The key pair 'devsecops-key' does not exist
```

**Solution:**
```powershell
# Create key pair
aws ec2 create-key-pair --key-name devsecops-key --query 'KeyMaterial' --output text > devsecops-key.pem

# Or update terraform.tfvars with existing key
key_name = "your-existing-key"
```

**Error 2: Insufficient instance capacity**
```
Error: Error launching source instance: InsufficientInstanceCapacity
```

**Solution:**
```hcl
# Change instance type or AZ in terraform.tfvars
instance_type = "t3.small"  # or t2.micro, t3a.micro
availability_zones = ["us-east-1b", "us-east-1c"]
```

**Error 3: State lock**
```
Error: Error acquiring the state lock
```

**Solution:**
```powershell
# View locks in DynamoDB
aws dynamodb scan --table-name terraform-state-lock

# Force unlock (use with caution!)
terraform force-unlock <lock-id>
```

**Error 4: Resource already exists**
```
Error: InvalidGroup.Duplicate: The security group 'xxx' already exists
```

**Solution:**
```powershell
# Import existing resource
terraform import module.security_groups.aws_security_group.app sg-xxxxx

# Or delete and recreate
terraform destroy -target=module.security_groups.aws_security_group.app
terraform apply
```

**Error 5: Credentials not configured**
```
Error: NoCredentialProviders: no valid providers in chain
```

**Solution:**
```powershell
# Configure AWS CLI
aws configure

# Or set environment variables
$env:AWS_ACCESS_KEY_ID="xxx"
$env:AWS_SECRET_ACCESS_KEY="xxx"
$env:AWS_REGION="us-east-1"
```

### Part 10.6: Infrastructure Verification Checklist
**Screen Recording: Text overlay + AWS Console**

✅ **Go through checklist:**

**Networking:**
- [ ] VPC created
- [ ] Subnets in multiple AZs
- [ ] Internet Gateway attached
- [ ] NAT Gateway operational
- [ ] Route tables configured correctly
- [ ] VPC Flow Logs enabled

**Compute:**
- [ ] Bastion host running with Elastic IP
- [ ] Application servers in private subnets
- [ ] IMDSv2 enforced
- [ ] EBS volumes encrypted
- [ ] IAM roles attached
- [ ] User data executed successfully

**Load Balancing:**
- [ ] ALB created and active
- [ ] Target group has healthy targets
- [ ] Application accessible via ALB DNS

**Security:**
- [ ] Security groups configured correctly
- [ ] No unnecessary open ports
- [ ] CloudTrail logging enabled
- [ ] GuardDuty enabled
- [ ] Secrets in Secrets Manager

**Monitoring:**
- [ ] CloudWatch Logs groups created
- [ ] Alarms configured
- [ ] SNS email subscription confirmed

**Backup:**
- [ ] Backup vault created
- [ ] Backup plan active
- [ ] Resources tagged for backup
- [ ] Recovery VPC configured

### Part 10.7: Cost Analysis
**Screen Recording: AWS Cost Explorer**

✅ **What to show:**
1. Navigate to Cost Explorer
2. Filter by tag: Project=devsecops-demo
3. Show daily costs breakdown:
   - EC2 instances
   - NAT Gateway
   - ALB
   - EBS volumes
   - Data transfer
4. Show monthly projection
5. Identify cost optimization opportunities

✅ **Narration Points:**
- "NAT Gateway is usually largest cost"
- "Consider single NAT for dev environments"
- "Use Savings Plans for production"
- "Delete unused resources"

### Part 10.8: Infrastructure Teardown
**Screen Recording: PowerShell + AWS Console**

```powershell
# Review what will be destroyed
terraform plan -destroy

# Destroy infrastructure
terraform destroy

# Confirm by typing 'yes'

# Monitor destruction progress
# (takes ~10-15 minutes)
```

✅ **Then verify in AWS Console:**
- EC2 instances terminated
- Load balancer deleted
- Target groups deleted
- NAT Gateways deleted
- Elastic IPs released
- S3 buckets emptied (manual)
- VPC deleted

✅ **Manual cleanup (show in Console):**
```powershell
# S3 buckets must be empty before deletion
# 1. Delete all objects in CloudTrail bucket
# 2. Delete all objects in backup bucket
# 3. Then Terraform can delete buckets

# Or using AWS CLI:
aws s3 rm s3://bucket-name --recursive
```

✅ **Narration Points:**
- "Always verify everything is deleted"
- "Check Cost Explorer next day"
- "S3 buckets require manual emptying"
- "Elastic IPs incur charges if not released"

---

## **FINAL DELIVERABLES**

### Deliverable 1: Complete Source Code
**Screen Recording: File Explorer + GitHub**

✅ **Show final structure:**
```
devsecops_project/
├── terraform/
│   ├── versions.tf
│   ├── provider.tf
│   ├── backend.tf
│   ├── variables.tf
│   ├── terraform.tfvars
│   ├── main.tf
│   ├── outputs.tf
│   ├── README.md
│   ├── .gitignore
│   └── modules/
│       ├── networking/
│       ├── security_groups/
│       ├── iam/
│       ├── compute/
│       ├── alb/
│       ├── secrets/
│       ├── monitoring/
│       ├── backup/
│       └── oidc/
├── docs/
│   ├── TUTORIAL_GUIDE.md
│   ├── TROUBLESHOOTING.md
│   └── SECURITY_CHECKLIST.md
└── .github/
    └── workflows/
        └── deploy.yml
```

**Push to GitHub:**
```powershell
git init
git add .
git commit -m "Complete AWS DevSecOps infrastructure"
git branch -M main
git remote add origin https://github.com/yourusername/aws-devsecops-terraform.git
git push -u origin main
```

### Deliverable 2: Architecture Diagram
**Show professional diagram with:**
- All AWS services
- Network topology
- Security boundaries
- Data flow
- Backup flow
- Monitoring flow

### Deliverable 3: Resource List
**Show comprehensive list in spreadsheet or table:**

| Resource Type | Resource Name | Purpose |
|--------------|---------------|---------|
| VPC | devsecops-demo-dev-vpc | Network isolation |
| Subnet (Public) | public-subnet-1, public-subnet-2 | Bastion, ALB |
| Subnet (Private) | private-subnet-1, private-subnet-2 | App servers |
| EC2 (Bastion) | bastion | SSH access point |
| EC2 (App) | app-1, app-2 | Application servers |
| ALB | devsecops-demo-alb | Load balancing |
| Security Groups | bastion-sg, app-sg, alb-sg | Firewall rules |
| IAM Roles | ec2-role, backup-role, cloudtrail-role | Permissions |
| Secrets | db-credentials, api-keys | Sensitive data |
| CloudTrail | main-trail | API logging |
| GuardDuty | detector | Threat detection |
| Backup Vault | main-vault | Backup storage |
| Recovery VPC | recovery-vpc | DR testing |

### Deliverable 4: Terraform Commands Reference
**Create quick reference card:**

```powershell
# Essential Commands
terraform init          # Initialize
terraform fmt          # Format code
terraform validate     # Validate syntax
terraform plan         # Preview changes
terraform apply        # Deploy infrastructure
terraform destroy      # Delete infrastructure
terraform output       # Show outputs
terraform state list   # List resources

# Advanced Commands
terraform workspace list        # List environments
terraform state show <resource> # Show resource details
terraform import <resource> <id> # Import existing resource
terraform taint <resource>      # Mark for recreation
```

### Deliverable 5: Security Checklist
**Show and explain:**

- [ ] IMDSv2 enforced on all EC2 instances
- [ ] EBS encryption enabled
- [ ] Secrets Manager for sensitive data
- [ ] Security groups follow least privilege
- [ ] Bastion host as single entry point
- [ ] Application servers in private subnets
- [ ] CloudTrail logging enabled
- [ ] GuardDuty threat detection enabled
- [ ] CloudWatch alarms configured
- [ ] SNS notifications active
- [ ] Backup plan automated
- [ ] Recovery VPC configured
- [ ] VPC Flow Logs enabled
- [ ] No hardcoded credentials
- [ ] IAM roles follow least privilege

### Deliverable 6: Troubleshooting Guide
**Common issues and solutions document**

### Deliverable 7: Cost Breakdown
**Monthly cost estimation:**
```
NAT Gateway: $32/month
EC2 (3 × t3.micro): $30/month
ALB: $22/month
EBS (3 × 20GB): $6/month
CloudTrail: $2/month
GuardDuty: $4/month
S3 storage: $1-2/month
Data transfer: $5-10/month
─────────────────────────
Total: ~$102/month
```

---

## **VIDEO PRODUCTION NOTES**

### Recording Setup:
- **Screen Resolution**: 1920x1080 (Full HD)
- **Screen Recording**: OBS Studio or Camtasia
- **Audio**: Clear microphone, no background noise
- **Code Editor**: VS Code with high contrast theme
- **Terminal**: PowerShell with readable font size
- **Browser**: Chrome with AWS Console

### Visual Elements:
- **Intro Title**: "AWS DevSecOps Infrastructure with Terraform"
- **Chapter Titles**: Clear text overlays
- **Code Highlighting**: Zoom in on important code sections
- **Mouse Highlighting**: Highlight cursor for visibility
- **Terminal Commands**: Show commands before executing
- **AWS Console**: Zoom in on relevant sections

### Pacing:
- **Explanation**: Slow and clear
- **Code Writing**: Type at readable speed or use snippets
- **Waiting**: Speed up long operations (Terraform apply)
- **Transitions**: Smooth between console and terminal

### Editing:
- Remove unnecessary waiting
- Add text annotations for key concepts
- Include side-by-side comparisons
- Add timestamps in video description
- Create separate shorter videos per chapter

---

## **TUTORIAL COMPLETION CHECKLIST**

Before publishing:
- [ ] All code tested and verified
- [ ] All screenshots current
- [ ] All AWS Console paths verified
- [ ] All commands tested on Windows
- [ ] Cost estimates updated
- [ ] README.md comprehensive
- [ ] GitHub repository ready
- [ ] Video edited and rendered
- [ ] YouTube description with timestamps
- [ ] Related links added
- [ ] Source code downloadable

---

**End of Tutorial Guide**
