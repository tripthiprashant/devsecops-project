# Monitoring Module Outputs
# Expose monitoring resources for reference

output "cloudtrail_arn" {
  description = "ARN of CloudTrail"
  value       = var.enable_cloudtrail ? aws_cloudtrail.main[0].arn : ""
}

output "guardduty_detector_id" {
  description = "ID of GuardDuty detector"
  value       = var.enable_guardduty ? aws_guardduty_detector.main[0].id : ""
}

output "sns_topic_arn" {
  description = "ARN of SNS topic for alarms"
  value       = aws_sns_topic.alarms.arn
}

output "cloudtrail_bucket_name" {
  description = "Name of CloudTrail S3 bucket"
  value       = var.enable_cloudtrail ? aws_s3_bucket.cloudtrail[0].id : ""
}

output "app_log_group_name" {
  description = "Name of application CloudWatch log group"
  value       = aws_cloudwatch_log_group.app.name
}
