output "codedeploy_service_role_arn" {
  description = "ARN of the AWS CodeDeploy service role."
  value       = aws_iam_role.codedeploy.arn
}

output "codedeploy_service_role_name" {
  description = "Name of the AWS CodeDeploy service role."
  value       = aws_iam_role.codedeploy.name
}
