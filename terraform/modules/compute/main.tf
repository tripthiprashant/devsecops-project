# Compute Module
# Creates EC2 instances: bastion host and application servers
# Implements security best practices: IMDSv2, EBS encryption, and SSM access

# Data source to get latest Ubuntu 22.04 AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical (Ubuntu) official AWS account

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

# ===========================
# Bastion Host (Public Subnet)
# ===========================
resource "aws_instance" "bastion" {
  count = var.enable_bastion ? 1 : 0

  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.bastion_instance_type
  key_name               = var.key_name
  subnet_id              = var.public_subnet_ids[0]
  vpc_security_group_ids = [var.bastion_sg_id]
  iam_instance_profile   = var.iam_instance_profile_name

  # Enable detailed monitoring
  monitoring = var.enable_detailed_monitoring

  # Require IMDSv2 for enhanced security
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = var.enable_imdsv2 ? "required" : "optional"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  # Enable EBS volume encryption
  root_block_device {
    encrypted             = var.enable_ebs_encryption
    volume_type           = "gp3"
    volume_size           = 20
    delete_on_termination = true

    tags = {
      Name = "${var.project_name}-${var.environment}-bastion-root"
    }
  }

  # User data script for initial setup
  user_data = base64encode(templatefile("${path.module}/user-data-bastion.sh", {
    hostname = "${var.project_name}-${var.environment}-bastion"
  }))

  tags = {
    Name = "${var.project_name}-${var.environment}-bastion"
    Role = "Bastion"
  }

  lifecycle {
    ignore_changes = [ami]
  }
}

# Elastic IP for bastion host (static public IP)
resource "aws_eip" "bastion" {
  count    = var.enable_bastion ? 1 : 0
  domain   = "vpc"
  instance = aws_instance.bastion[0].id

  tags = {
    Name = "${var.project_name}-${var.environment}-bastion-eip"
  }

  depends_on = [aws_instance.bastion]
}

# ===========================
# Application Servers (Private Subnets)
# ===========================
resource "aws_instance" "app" {
  count = var.app_instance_count

  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = element(var.private_subnet_ids, count.index)
  vpc_security_group_ids = [var.app_sg_id]
  iam_instance_profile   = var.iam_instance_profile_name

  # Enable detailed monitoring
  monitoring = var.enable_detailed_monitoring

  # Require IMDSv2 for enhanced security
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = var.enable_imdsv2 ? "required" : "optional"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  # Enable EBS volume encryption
  root_block_device {
    encrypted             = var.enable_ebs_encryption
    volume_type           = "gp3"
    volume_size           = 20
    delete_on_termination = true

    tags = {
      Name = "${var.project_name}-${var.environment}-app-${count.index + 1}-root"
    }
  }

  # User data script for application setup
  user_data = base64encode(templatefile("${path.module}/user-data-app.sh", {
    hostname = "${var.project_name}-${var.environment}-app-${count.index + 1}"
    app_port = var.app_port
  }))

  tags = {
    Name   = "${var.project_name}-${var.environment}-app-${count.index + 1}"
    Role   = "Application"
    Backup = "true" # Tag for AWS Backup selection
  }

  lifecycle {
    ignore_changes = [ami]
  }
}
