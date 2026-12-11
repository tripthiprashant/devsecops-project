
# ===========================
# Networking Outputs
# ===========================

output "vpc_id" {
  description = "ID of the VPC"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value       = module.networking.private_subnet_ids
}

# ===========================
# Compute Outputs
# ===========================

output "bastion_public_ip" {
  description = "Public IP address of bastion host"
  value       = module.compute.bastion_public_ip
}

output "app_instance_ids" {
  description = "IDs of application EC2 instances"
  value       = module.compute.app_instance_ids
}

output "app_private_ips" {
  description = "Private IP addresses of application instances"
  value       = module.compute.app_private_ips
}

# ===========================
# Load Balancer Outputs
# ===========================

output "alb_dns_name" {
  description = "DNS name of Application Load Balancer"
  value       = module.alb.alb_dns_name
}

output "application_url" {
  description = "Application URL"
  value       = "http://${module.alb.alb_dns_name}"
}

# ===========================
# Monitoring Outputs
# ===========================

output "cloudtrail_bucket" {
  description = "S3 bucket name for CloudTrail logs"
  value       = module.monitoring.cloudtrail_bucket_name
}

output "guardduty_detector_id" {
  description = "GuardDuty detector ID"
  value       = module.monitoring.guardduty_detector_id
}

output "sns_topic_arn" {
  description = "SNS topic ARN for alarm notifications"
  value       = module.monitoring.sns_topic_arn
}

# ===========================
# Backup Outputs
# ===========================

output "backup_vault_arn" {
  description = "ARN of AWS Backup vault"
  value       = module.backup.backup_vault_arn
}

output "backup_bucket_name" {
  description = "S3 bucket name for backups"
  value       = module.backup.backup_bucket_name
}

output "recovery_vpc_id" {
  description = "ID of recovery VPC"
  value       = module.backup.recovery_vpc_id
}

# ===========================
# Secrets Outputs
# ===========================

output "secrets_arns" {
  description = "ARNs of Secrets Manager secrets"

  value = {
    db_credentials = module.secrets.db_credentials_arn
    api_keys       = module.secrets.api_keys_arn
    app_config     = module.secrets.app_config_arn
  }

  sensitive = true
}

# ===========================
# GitHub OIDC Outputs
# ===========================

output "github_actions_role_arn" {
  description = "ARN of GitHub Actions IAM role"
  value       = module.oidc.github_actions_role_arn
}

# ===========================
# Connection Instructions
# ===========================

output "ssh_instructions" {
  description = "Instructions for SSH access"

  value = var.enable_bastion ? format(
    "SSH to Bastion:\nssh -i ~/.ssh/%s.pem ubuntu@%s\n\nSSH to App Server (via bastion):\nssh -i ~/.ssh/%s.pem -J ubuntu@%s ubuntu@%s",
    var.key_name,
    module.compute.bastion_public_ip,
    var.key_name,
    module.compute.bastion_public_ip,
    try(module.compute.app_private_ips[0], "No application instance available")
  ) : "Bastion host is disabled. Use Systems Manager Session Manager."
}

# ===========================
# Next Steps
# ===========================

output "next_steps" {
  description = "Next steps after infrastructure creation"

  value = <<-EOT
    Infrastructure deployment details:

    1. Application URL: http://${module.alb.alb_dns_name}
    2. Confirm SNS email subscription.
    3. SSH to bastion: ${var.enable_bastion ? module.compute.bastion_public_ip : "Use SSM"}
    4. Review CloudTrail logs in S3.
    5. Check GuardDuty findings in AWS Console.
    6. Verify backup plan in AWS Backup Console.

    Security Resources:
    - Secrets Manager
    - CloudTrail
    - GuardDuty

    Backup and Recovery:
    - Backup Vault: ${module.backup.backup_vault_arn}
    - Recovery VPC: ${module.backup.recovery_vpc_id}
  EOT
}
