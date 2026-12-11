# Backup Module Outputs
# Expose backup resources for verification and monitoring

output "backup_vault_arn" {
  description = "ARN of AWS Backup vault"
  value       = aws_backup_vault.main.arn
}

output "backup_plan_id" {
  description = "ID of AWS Backup plan"
  value       = aws_backup_plan.main.id
}

output "backup_bucket_name" {
  description = "Name of S3 backup bucket"
  value       = aws_s3_bucket.backup.id
}

output "backup_bucket_arn" {
  description = "ARN of S3 backup bucket"
  value       = aws_s3_bucket.backup.arn
}

output "recovery_vpc_id" {
  description = "ID of recovery VPC"
  value       = aws_vpc.recovery.id
}

output "recovery_subnet_id" {
  description = "ID of recovery subnet"
  value       = aws_subnet.recovery.id
}

output "recovery_sg_id" {
  description = "ID of recovery security group"
  value       = aws_security_group.recovery.id
}
