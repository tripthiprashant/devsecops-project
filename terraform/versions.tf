# Terraform and Provider Version Constraints
# This file specifies the required Terraform version and provider versions
# for consistent infrastructure provisioning across different environments

terraform {
  # Require Terraform version 1.0 or higher
  # Using ~> allows patch version updates (1.x.x)
  required_version = ">= 1.0"

  # Define required providers with version constraints
  required_providers {
    # AWS Provider - manages AWS resources
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0" # Allow minor version updates (5.x.x)
    }

    # Random Provider - generates random values for unique naming
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }

    # TLS Provider - generates TLS certificates and keys if needed
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}
