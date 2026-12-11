
# =====================================================
# AWS DEVSECOPS PROJECT - ROOT VARIABLES
# Region: Asia Pacific (Mumbai) - ap-south-1
# =====================================================

# ===========================
# General Configuration
# ===========================

variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
  default     = "ap-south-1"
}

variable "environment" {
  description = "Environment name (dev, staging, production)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "production"], var.environment)
    error_message = "Environment must be dev, staging, or production."
  }
}

variable "project_name" {
  description = "Project name used for resource naming and tagging"
  type        = string
}

variable "owner" {
  description = "Owner of the infrastructure resources"
  type        = string
}

variable "cost_center" {
  description = "Cost center for billing and cost allocation"
  type        = string
  default     = "Engineering"
}

# ===========================
# Networking Configuration
# ===========================

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "VPC CIDR must be a valid IPv4 CIDR block."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private application subnets"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "availability_zones" {
  description = "Availability zones for Mumbai region"
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for private subnet internet access"
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "Use a single NAT Gateway instead of one per AZ"
  type        = bool
  default     = true
}

# ===========================
# Compute Configuration
# ===========================

variable "instance_type" {
  description = "EC2 instance type for application servers"
  type        = string
  default     = "t3.micro"
}

variable "bastion_instance_type" {
  description = "EC2 instance type for bastion host"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Existing EC2 key pair name in ap-south-1"
  type        = string
}

variable "enable_bastion" {
  description = "Enable bastion host for SSH access"
  type        = bool
  default     = true
}

variable "enable_ssm" {
  description = "Enable AWS Systems Manager Session Manager"
  type        = bool
  default     = true
}

variable "enable_imdsv2" {
  description = "Require IMDSv2 for EC2 instance metadata"
  type        = bool
  default     = true
}

variable "enable_ebs_encryption" {
  description = "Enable EBS volume encryption"
  type        = bool
  default     = true
}

variable "app_instance_count" {
  description = "Number of application EC2 instances"
  type        = number
  default     = 2

  validation {
    condition     = var.app_instance_count >= 1
    error_message = "At least one application instance must be configured."
  }
}

# ===========================
# Security Configuration
# ===========================

variable "allowed_ssh_cidr" {
  description = "CIDR blocks allowed to SSH to bastion host"
  type        = list(string)
  default     = ["122.179.88.69/32"]
}

variable "allowed_https_cidr" {
  description = "CIDR blocks allowed to access ALB"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "enable_guardduty" {
  description = "Enable AWS GuardDuty threat detection"
  type        = bool
  default     = true
}

variable "enable_cloudtrail" {
  description = "Enable AWS CloudTrail logging"
  type        = bool
  default     = true
}

# ===========================
# Monitoring Configuration
# ===========================

variable "sns_email_endpoints" {
  description = "Email addresses for SNS alarm notifications"
  type        = list(string)
  default     = []
}

variable "cloudwatch_retention_days" {
  description = "CloudWatch Logs retention period in days"
  type        = number
  default     = 30
}

variable "enable_detailed_monitoring" {
  description = "Enable detailed CloudWatch monitoring for EC2"
  type        = bool
  default     = true
}

# ===========================
# Backup Configuration
# ===========================

variable "backup_retention_days" {
  description = "Number of days to retain backups"
  type        = number
  default     = 30
}

variable "backup_schedule" {
  description = "AWS Backup schedule in UTC"
  type        = string
  default     = "cron(0 2 * * ? *)"
}

variable "enable_backup_vault_lock" {
  description = "Enable AWS Backup Vault Lock"
  type        = bool
  default     = false
}

variable "enable_s3_versioning" {
  description = "Enable S3 bucket versioning for backups"
  type        = bool
  default     = true
}

# ===========================
# GitHub OIDC Configuration
# ===========================

variable "github_org" {
  description = "GitHub organization or username"
  type        = string
  default     = ""
}

variable "github_repo" {
  description = "GitHub repository name"
  type        = string
  default     = ""
}

variable "enable_github_oidc" {
  description = "Enable GitHub Actions OIDC authentication"
  type        = bool
  default     = false
}

# ===========================
# Application Configuration
# ===========================

variable "app_port" {
  description = "Application port number"
  type        = number
  default     = 80
}

variable "health_check_path" {
  description = "ALB health check path"
  type        = string
  default     = "/"
}

variable "health_check_interval" {
  description = "ALB health check interval in seconds"
  type        = number
  default     = 30
}

variable "health_check_timeout" {
  description = "ALB health check timeout in seconds"
  type        = number
  default     = 5
}

variable "healthy_threshold" {
  description = "Number of consecutive successful health checks"
  type        = number
  default     = 2
}

variable "unhealthy_threshold" {
  description = "Number of consecutive failed health checks"
  type        = number
  default     = 2
}
