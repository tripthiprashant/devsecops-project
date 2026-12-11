# OIDC Module Outputs
# Expose OIDC provider and role information for GitHub Actions

output "github_oidc_provider_arn" {
  description = "ARN of GitHub OIDC provider"
  value       = var.enable_github_oidc ? aws_iam_openid_connect_provider.github[0].arn : ""
}

output "github_actions_role_arn" {
  description = "ARN of GitHub Actions IAM role"
  value       = var.enable_github_oidc ? aws_iam_role.github_actions[0].arn : ""
}

output "github_actions_role_name" {
  description = "Name of GitHub Actions IAM role"
  value       = var.enable_github_oidc ? aws_iam_role.github_actions[0].name : ""
}
