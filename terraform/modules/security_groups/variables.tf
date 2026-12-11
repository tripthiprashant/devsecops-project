# Security Groups Module Variables
# Input variables for security group configuration

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where security groups will be created"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block for internal traffic"
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "CIDR blocks allowed to SSH to bastion"
  type        = list(string)
}

variable "allowed_https_cidr" {
  description = "CIDR blocks allowed to access ALB"
  type        = list(string)
}

variable "app_port" {
  description = "Application port number"
  type        = number
  default     = 80
}
