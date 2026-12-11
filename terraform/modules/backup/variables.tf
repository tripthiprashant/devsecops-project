# Backup Module Variables
# Input variables for AWS Backup and disaster recovery configuration

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "backup_role_arn" {
  description = "IAM role ARN for AWS Backup"
  type        = string
}

variable "backup_retention_days" {
  description = "Number of days to retain backups"
  type        = number
  default     = 30
}

variable "backup_schedule" {
  description = "Cron expression for backup schedule"
  type        = string
  default     = "cron(0 2 * * ? *)"
}

variable "enable_s3_versioning" {
  description = "Enable S3 bucket versioning"
  type        = bool
  default     = true
}

variable "recovery_vpc_cidr" {
  description = "CIDR block for recovery VPC"
  type        = string
  default     = "10.100.0.0/16"
}

variable "recovery_subnet_cidr" {
  description = "CIDR block for recovery subnet"
  type        = string
  default     = "10.100.1.0/24"
}

variable "recovery_az" {
  description = "Availability zone for recovery subnet"
  type        = string
  default     = "us-east-1a"
}
