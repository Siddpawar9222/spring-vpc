output "github_oidc_provider_arn" {
  description = "ARN of the GitHub OIDC provider."
  value       = local.oidc_provider_arn
}

output "github_backend_role_arn" {
  description = "IAM Role ARN to configure in the backend GitHub repository (AWS_ROLE_ARN)."
  value       = aws_iam_role.github_backend.arn
}

output "github_frontend_role_arn" {
  description = "IAM Role ARN to configure in the frontend GitHub repository (AWS_ROLE_ARN)."
  value       = aws_iam_role.github_frontend.arn
}
