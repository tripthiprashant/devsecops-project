# Secrets Module Variables
# Input variables for AWS Secrets Manager configuration

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}
