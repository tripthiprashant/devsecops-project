# IAM Module Variables
# Input variables for IAM roles and policies configuration

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "enable_ssm" {
  description = "Enable Systems Manager permissions"
  type        = bool
  default     = true
}

variable "enable_cloudwatch" {
  description = "Enable CloudWatch permissions"
  type        = bool
  default     = true
}

variable "backup_bucket_arn" {
  description = "ARN of S3 backup bucket"
  type        = string
  default     = ""
}
