output "log_group_arns" {
  description = "ARNs of all CloudWatch Log Groups for EC2 IAM permissions."
  value = [
    aws_cloudwatch_log_group.ec2_system.arn,
    aws_cloudwatch_log_group.spring_boot.arn,
    aws_cloudwatch_log_group.nginx_access.arn,
    aws_cloudwatch_log_group.nginx_error.arn,
    aws_cloudwatch_log_group.codedeploy_agent.arn,
  ]
}

output "log_group_names" {
  description = "Names of all CloudWatch Log Groups."
  value = [
    aws_cloudwatch_log_group.ec2_system.name,
    aws_cloudwatch_log_group.spring_boot.name,
    aws_cloudwatch_log_group.nginx_access.name,
    aws_cloudwatch_log_group.nginx_error.name,
    aws_cloudwatch_log_group.codedeploy_agent.name,
  ]
}

output "sns_alerts_topic_arn" {
  description = "ARN of the SNS topic for operational alerts."
  value       = aws_sns_topic.alerts.arn
}

output "ec2_status_check_alarm_name" {
  description = "Name of the EC2 status check alarm."
  value       = aws_cloudwatch_metric_alarm.ec2_status_check.alarm_name
}
