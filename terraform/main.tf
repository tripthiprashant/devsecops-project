# Main Terraform Configuration
# This file orchestrates all modules to create the complete AWS infrastructure
# Modules are called in dependency order: networking -> security -> compute -> alb -> monitoring -> backup

# ===========================
# Local Variables
# ===========================
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# ===========================
# Networking Module
# ===========================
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

# ===========================
# Security Groups Module
# ===========================
module "security_groups" {
  source = "./modules/security_groups"

  project_name       = var.project_name
  environment        = var.environment
  vpc_id             = module.networking.vpc_id
  vpc_cidr           = module.networking.vpc_cidr
  allowed_ssh_cidr   = var.allowed_ssh_cidr
  allowed_https_cidr = var.allowed_https_cidr
  app_port           = var.app_port

  depends_on = [module.networking]
}

# ===========================
# IAM Module
# ===========================
module "iam" {
  source = "./modules/iam"

  project_name      = var.project_name
  environment       = var.environment
  enable_ssm        = var.enable_ssm
  enable_cloudwatch = var.enable_detailed_monitoring
}

# ===========================
# Secrets Manager Module
# ===========================
module "secrets" {
  source = "./modules/secrets"

  project_name = var.project_name
  environment  = var.environment
}

# ===========================
# Compute Module
# ===========================
module "compute" {
  source = "./modules/compute"

  project_name               = var.project_name
  environment                = var.environment
  instance_type              = var.instance_type
  bastion_instance_type      = var.bastion_instance_type
  key_name                   = var.key_name
  public_subnet_ids          = module.networking.public_subnet_ids
  private_subnet_ids         = module.networking.private_subnet_ids
  bastion_sg_id              = module.security_groups.bastion_sg_id
  app_sg_id                  = module.security_groups.app_sg_id
  iam_instance_profile_name  = module.iam.ec2_instance_profile_name
  enable_bastion             = var.enable_bastion
  enable_imdsv2              = var.enable_imdsv2
  enable_ebs_encryption      = var.enable_ebs_encryption
  enable_detailed_monitoring = var.enable_detailed_monitoring
  app_instance_count         = var.app_instance_count
  app_port                   = var.app_port

  depends_on = [
    module.networking,
    module.security_groups,
    module.iam
  ]
}

# ===========================
# Application Load Balancer Module
# ===========================
module "alb" {
  source = "./modules/alb"

  project_name          = var.project_name
  environment           = var.environment
  vpc_id                = module.networking.vpc_id
  public_subnet_ids     = module.networking.public_subnet_ids
  alb_sg_id             = module.security_groups.alb_sg_id
  app_port              = var.app_port
  health_check_path     = var.health_check_path
  health_check_interval = var.health_check_interval
  health_check_timeout  = var.health_check_timeout
  healthy_threshold     = var.healthy_threshold
  unhealthy_threshold   = var.unhealthy_threshold

  app_instance_count = var.app_instance_count
  app_instance_ids   = module.compute.app_instance_ids

  depends_on = [module.compute]
}

# ===========================
# Monitoring Module
# ===========================
module "monitoring" {
  source = "./modules/monitoring"

  project_name              = var.project_name
  environment               = var.environment
  enable_cloudtrail         = var.enable_cloudtrail
  enable_guardduty          = var.enable_guardduty
  cloudwatch_retention_days = var.cloudwatch_retention_days
  sns_email_endpoints       = var.sns_email_endpoints
  app_instance_ids          = module.compute.app_instance_ids
  cloudtrail_role_arn       = module.iam.cloudtrail_role_arn

  # Extract ARN suffixes for CloudWatch alarms
  target_group_arn_suffix = module.alb.target_group_arn_suffix
  alb_arn_suffix          = module.alb.alb_arn_suffix
  app_instance_count      = var.app_instance_count

  depends_on = [
    module.compute,
    module.alb
  ]
}

# ===========================
# Backup Module
# ===========================
module "backup" {
  source = "./modules/backup"

  project_name          = var.project_name
  environment           = var.environment
  backup_role_arn       = module.iam.backup_role_arn
  backup_retention_days = var.backup_retention_days
  backup_schedule       = var.backup_schedule
  enable_s3_versioning  = var.enable_s3_versioning
  recovery_vpc_cidr     = "10.100.0.0/16"
  recovery_subnet_cidr  = "10.100.1.0/24"
  recovery_az           = var.availability_zones[0]

  depends_on = [module.compute]
}

# ===========================
# GitHub OIDC Module (Optional)
# ===========================
module "oidc" {
  source = "./modules/oidc"

  project_name       = var.project_name
  environment        = var.environment
  enable_github_oidc = var.enable_github_oidc
  github_org         = var.github_org
  github_repo        = var.github_repo
}
