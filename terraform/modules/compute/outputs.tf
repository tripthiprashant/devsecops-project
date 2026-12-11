# Compute Module Outputs
# Expose EC2 instance information

output "bastion_instance_id" {
  description = "Instance ID of bastion host"
  value       = var.enable_bastion ? aws_instance.bastion[0].id : ""
}

output "bastion_public_ip" {
  description = "Public IP address of bastion host"
  value       = var.enable_bastion ? aws_eip.bastion[0].public_ip : ""
}

output "app_instance_ids" {
  description = "List of application instance IDs"
  value       = aws_instance.app[*].id
}

output "app_private_ips" {
  description = "List of application instance private IPs"
  value       = aws_instance.app[*].private_ip
}

output "ami_id" {
  description = "AMI ID used for instances"
  value       = data.aws_ami.ubuntu.id
}
