# Monitoring Module Variables
# Input variables for monitoring and security services configuration

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "enable_cloudtrail" {
  description = "Enable CloudTrail logging"
  type        = bool
  default     = true
}

variable "enable_guardduty" {
  description = "Enable GuardDuty threat detection"
  type        = bool
  default     = true
}

variable "cloudwatch_retention_days" {
  description = "CloudWatch Logs retention period in days"
  type        = number
  default     = 30
}

variable "sns_email_endpoints" {
  description = "Email addresses for SNS alarm notifications"
  type        = list(string)
  default     = []
}

variable "cloudtrail_role_arn" {
  description = "IAM role ARN for CloudTrail"
  type        = string
}

variable "target_group_arn_suffix" {
  description = "ARN suffix of ALB target group"
  type        = string
}

variable "alb_arn_suffix" {
  description = "ARN suffix of Application Load Balancer"
  type        = string
}
variable "app_instance_count" {
  description = "Number of application EC2 instances"
  type        = number
}

variable "app_instance_ids" {
  description = "IDs of application EC2 instances"
  type        = list(string)
}