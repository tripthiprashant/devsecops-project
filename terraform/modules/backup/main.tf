
# ==========================================
# BACKUP MODULE
# Creates AWS Backup Vault, Backup Plan,
# S3 Bucket and Recovery Infrastructure
# ==========================================

# ==========================================
# DATA SOURCE - CURRENT AWS ACCOUNT
# ==========================================

data "aws_caller_identity" "current" {}

# ==========================================
# S3 BUCKET FOR BACKUPS
# ==========================================

resource "aws_s3_bucket" "backup" {
  bucket = "${var.project_name}-${var.environment}-backup-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name        = "${var.project_name}-${var.environment}-backup"
    Environment = var.environment
    Project     = var.project_name
    Purpose     = "Disaster Recovery"
  }
}

# ==========================================
# S3 BUCKET VERSIONING
# ==========================================

resource "aws_s3_bucket_versioning" "backup" {
  bucket = aws_s3_bucket.backup.id

  versioning_configuration {
    status = var.enable_s3_versioning ? "Enabled" : "Suspended"
  }
}

# ==========================================
# S3 SERVER-SIDE ENCRYPTION
# ==========================================

resource "aws_s3_bucket_server_side_encryption_configuration" "backup" {
  bucket = aws_s3_bucket.backup.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }

    bucket_key_enabled = true
  }
}

# ==========================================
# BLOCK PUBLIC ACCESS
# ==========================================

resource "aws_s3_bucket_public_access_block" "backup" {
  bucket = aws_s3_bucket.backup.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ==========================================
# S3 LIFECYCLE CONFIGURATION
# Retain backups according to configured days.
# No Glacier transition to avoid invalid
# expiration/transition configuration.
# ==========================================

resource "aws_s3_bucket_lifecycle_configuration" "backup" {
  bucket = aws_s3_bucket.backup.id

  rule {
    id     = "backup-retention-policy"
    status = "Enabled"

    filter {}

    expiration {
      days = var.backup_retention_days
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }

  depends_on = [
    aws_s3_bucket_versioning.backup
  ]
}

# ==========================================
# AWS BACKUP VAULT
# ==========================================

resource "aws_backup_vault" "main" {
  name = "${var.project_name}-${var.environment}-vault"

  tags = {
    Name        = "${var.project_name}-${var.environment}-vault"
    Environment = var.environment
    Project     = var.project_name
  }
}

# ==========================================
# AWS BACKUP PLAN
# ==========================================

resource "aws_backup_plan" "main" {
  name = "${var.project_name}-${var.environment}-plan"

  rule {
    rule_name         = "daily_backup"
    target_vault_name = aws_backup_vault.main.name
    schedule          = var.backup_schedule

    lifecycle {
      delete_after = var.backup_retention_days
    }

    recovery_point_tags = {
      BackupPlan = "${var.project_name}-${var.environment}"
    }
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-backup-plan"
    Environment = var.environment
    Project     = var.project_name
  }
}

# ==========================================
# BACKUP SELECTION
# Select EC2 resources using the Backup=true tag
# ==========================================

resource "aws_backup_selection" "ec2" {
  name         = "${var.project_name}-${var.environment}-ec2-selection"
  plan_id      = aws_backup_plan.main.id
  iam_role_arn = var.backup_role_arn

  selection_tag {
    type  = "STRINGEQUALS"
    key   = "Backup"
    value = "true"
  }
}

# ==========================================
# RECOVERY VPC
# Isolated VPC for disaster recovery
# ==========================================

resource "aws_vpc" "recovery" {
  cidr_block           = var.recovery_vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name        = "${var.project_name}-${var.environment}-recovery-vpc"
    Type        = "Recovery"
    Environment = var.environment
    Project     = var.project_name
  }
}

# ==========================================
# RECOVERY SUBNET
# ==========================================

resource "aws_subnet" "recovery" {
  vpc_id            = aws_vpc.recovery.id
  cidr_block        = var.recovery_subnet_cidr
  availability_zone = var.recovery_az

  tags = {
    Name        = "${var.project_name}-${var.environment}-recovery-subnet"
    Type        = "Recovery"
    Environment = var.environment
    Project     = var.project_name
  }
}

# ==========================================
# RECOVERY INTERNET GATEWAY
# ==========================================

resource "aws_internet_gateway" "recovery" {
  vpc_id = aws_vpc.recovery.id

  tags = {
    Name        = "${var.project_name}-${var.environment}-recovery-igw"
    Environment = var.environment
    Project     = var.project_name
  }
}

# ==========================================
# RECOVERY ROUTE TABLE
# ==========================================

resource "aws_route_table" "recovery" {
  vpc_id = aws_vpc.recovery.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.recovery.id
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-recovery-rt"
    Environment = var.environment
    Project     = var.project_name
  }
}

# ==========================================
# RECOVERY ROUTE TABLE ASSOCIATION
# ==========================================

resource "aws_route_table_association" "recovery" {
  subnet_id      = aws_subnet.recovery.id
  route_table_id = aws_route_table.recovery.id
}

# ==========================================
# RECOVERY SECURITY GROUP
# ==========================================

resource "aws_security_group" "recovery" {
  name_prefix = "${var.project_name}-${var.environment}-recovery-"

  description = "Security group for recovery environment"

  vpc_id = aws_vpc.recovery.id

  # SSH access
  # IMPORTANT: Restrict this CIDR to your own public IP
  # before using this recovery environment.

  ingress {
    description = "SSH access - restrict before production"

    from_port   = 22
    to_port     = 22
    protocol    = "tcp"

    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTP access

  ingress {
    description = "HTTP access"

    from_port   = 80
    to_port     = 80
    protocol    = "tcp"

    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound access

  egress {
    description = "Allow outbound traffic"

    from_port   = 0
    to_port     = 0
    protocol    = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-recovery-sg"
    Environment = var.environment
    Project     = var.project_name
  }

  lifecycle {
    create_before_destroy = true
  }
}
