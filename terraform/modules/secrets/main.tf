# Secrets Manager Module
# Creates and manages application secrets using AWS Secrets Manager
# Implements encryption and rotation for sensitive data

# Random password generation for demo purposes
resource "random_password" "db_password" {
  length  = 16
  special = true
}

# ===========================
# Database Credentials Secret
# ===========================
resource "aws_secretsmanager_secret" "db_credentials" {
  name_prefix             = "${var.project_name}/${var.environment}/db-credentials-"
  description             = "Database credentials for ${var.project_name} ${var.environment}"
  recovery_window_in_days = 7

  tags = {
    Name        = "${var.project_name}-${var.environment}-db-credentials"
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "db_credentials" {
  secret_id = aws_secretsmanager_secret.db_credentials.id
  secret_string = jsonencode({
    username = "admin"
    password = random_password.db_password.result
    engine   = "postgres"
    host     = "localhost"
    port     = 5432
    dbname   = "${var.project_name}_${var.environment}"
  })
}

# ===========================
# API Keys Secret
# ===========================
resource "aws_secretsmanager_secret" "api_keys" {
  name_prefix             = "${var.project_name}/${var.environment}/api-keys-"
  description             = "API keys for ${var.project_name} ${var.environment}"
  recovery_window_in_days = 7

  tags = {
    Name        = "${var.project_name}-${var.environment}-api-keys"
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "api_keys" {
  secret_id = aws_secretsmanager_secret.api_keys.id
  secret_string = jsonencode({
    primary_api_key   = "demo-primary-key-${random_password.db_password.result}"
    secondary_api_key = "demo-secondary-key-${random_password.db_password.result}"
  })
}

# ===========================
# Application Config Secret
# ===========================
resource "aws_secretsmanager_secret" "app_config" {
  name_prefix             = "${var.project_name}/${var.environment}/app-config-"
  description             = "Application configuration for ${var.project_name} ${var.environment}"
  recovery_window_in_days = 7

  tags = {
    Name        = "${var.project_name}-${var.environment}-app-config"
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "app_config" {
  secret_id = aws_secretsmanager_secret.app_config.id
  secret_string = jsonencode({
    environment     = var.environment
    debug_mode      = false
    log_level       = "INFO"
    max_connections = 100
  })
}
