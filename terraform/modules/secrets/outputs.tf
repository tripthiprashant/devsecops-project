# Secrets Module Outputs
# Expose secret ARNs for IAM policy references

output "db_credentials_arn" {
  description = "ARN of database credentials secret"
  value       = aws_secretsmanager_secret.db_credentials.arn
}

output "api_keys_arn" {
  description = "ARN of API keys secret"
  value       = aws_secretsmanager_secret.api_keys.arn
}

output "app_config_arn" {
  description = "ARN of application config secret"
  value       = aws_secretsmanager_secret.app_config.arn
}
