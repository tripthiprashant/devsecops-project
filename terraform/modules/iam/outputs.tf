# IAM Module Outputs
# Expose IAM roles and instance profiles for EC2 instances

output "ec2_instance_profile_name" {
  description = "Name of EC2 instance profile"
  value       = aws_iam_instance_profile.ec2.name
}

output "ec2_role_arn" {
  description = "ARN of EC2 IAM role"
  value       = aws_iam_role.ec2.arn
}

output "ec2_role_name" {
  description = "Name of EC2 IAM role"
  value       = aws_iam_role.ec2.name
}

output "backup_role_arn" {
  description = "ARN of AWS Backup service role"
  value       = aws_iam_role.backup.arn
}

output "cloudtrail_role_arn" {
  description = "ARN of CloudTrail service role"
  value       = aws_iam_role.cloudtrail.arn
}
