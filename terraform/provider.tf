# AWS Provider Configuration
# This file configures the AWS provider with region and default tags
# Tags are automatically applied to all resources created by Terraform

provider "aws" {
  # AWS Region where resources will be created
  # Can be overridden via AWS_REGION environment variable
  region = var.aws_region

  # Default tags applied to ALL AWS resources
  # Helps with cost allocation, resource tracking, and compliance
  default_tags {
    tags = {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
      Owner       = var.owner
      CostCenter  = var.cost_center
    }
  }
}

# Provider configuration for AWS Backup (uses same region)
provider "aws" {
  alias  = "backup"
  region = var.aws_region

  default_tags {
    tags = {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
      Service     = "Backup"
    }
  }
}
