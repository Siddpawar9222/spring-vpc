variable "create_github_oidc_provider" {
  description = "Whether to create the GitHub OIDC provider in IAM (set false if already created in this AWS account)."
  type        = bool
  default     = true
}

variable "aws_region" {
  description = "AWS region."
  type        = string
}

variable "role_name_prefix" {
  description = "Prefix for GitHub Actions IAM roles."
  type        = string
}

variable "github_org" {
  description = "GitHub organization or username owning the repositories."
  type        = string
}

variable "github_backend_repo" {
  description = "GitHub repository name for the Spring Boot backend."
  type        = string
}

variable "github_frontend_repo" {
  description = "GitHub repository name for the React frontend."
  type        = string
}

variable "github_deploy_branch" {
  description = "Branch allowed to assume the deployment roles via OIDC."
  type        = string
}

variable "deployment_bucket_arn" {
  description = "ARN of the S3 deployment artifact bucket."
  type        = string
}

variable "backend_app_name" {
  description = "CodeDeploy backend application name."
  type        = string
}

variable "backend_deployment_group_arn" {
  description = "CodeDeploy backend deployment group ARN."
  type        = string
}

variable "frontend_app_name" {
  description = "CodeDeploy frontend application name."
  type        = string
}

variable "frontend_deployment_group_arn" {
  description = "CodeDeploy frontend deployment group ARN."
  type        = string
}

variable "tags" {
  description = "Tags applied to GitHub OIDC IAM resources."
  type        = map(string)
}
