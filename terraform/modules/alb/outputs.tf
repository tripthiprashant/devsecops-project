# ALB Module Outputs
# Expose ALB DNS name and ARN for access and monitoring

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.main.dns_name
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.main.arn
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = aws_lb.main.zone_id
}

output "target_group_arn" {
  description = "ARN of the target group"
  value       = aws_lb_target_group.app.arn
}

output "target_group_name" {
  description = "Name of the target group"
  value       = aws_lb_target_group.app.name
}

output "target_group_arn_suffix" {
  description = "ARN suffix of the target group for CloudWatch"
  value       = aws_lb_target_group.app.arn_suffix
}

output "alb_arn_suffix" {
  description = "ARN suffix of the ALB for CloudWatch"
  value       = aws_lb.main.arn_suffix
}
