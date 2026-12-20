output "backend_app_name" {
  description = "CodeDeploy backend application name."
  value       = aws_codedeploy_app.backend.name
}

output "backend_deployment_group_name" {
  description = "CodeDeploy backend deployment group name."
  value       = aws_codedeploy_deployment_group.backend.deployment_group_name
}

output "backend_deployment_group_arn" {
  description = "CodeDeploy backend deployment group ARN."
  value       = aws_codedeploy_deployment_group.backend.arn
}

output "frontend_app_name" {
  description = "CodeDeploy frontend application name."
  value       = aws_codedeploy_app.frontend.name
}

output "frontend_deployment_group_name" {
  description = "CodeDeploy frontend deployment group name."
  value       = aws_codedeploy_deployment_group.frontend.deployment_group_name
}

output "frontend_deployment_group_arn" {
  description = "CodeDeploy frontend deployment group ARN."
  value       = aws_codedeploy_deployment_group.frontend.arn
}
