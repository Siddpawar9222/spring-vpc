variable "backend_app_name" {
  description = "CodeDeploy application name for the Spring Boot backend."
  type        = string
}

variable "frontend_app_name" {
  description = "CodeDeploy application name for the React frontend."
  type        = string
}

variable "backend_deployment_group_name" {
  description = "CodeDeploy deployment group name for the backend."
  type        = string
}

variable "frontend_deployment_group_name" {
  description = "CodeDeploy deployment group name for the frontend."
  type        = string
}

variable "codedeploy_service_role_arn" {
  description = "ARN of the CodeDeploy service role."
  type        = string
}

variable "target_ec2_name_tag" {
  description = "Name tag value of the target EC2 instance(s)."
  type        = string
}

variable "target_ec2_env_tag" {
  description = "Environment tag value of the target EC2 instance(s) when not using ASG."
  type        = string
}

variable "autoscaling_group_names" {
  description = "List of Auto Scaling Group names targeted by CodeDeploy."
  type        = list(string)
  default     = []
}

variable "target_group_name" {
  description = "ALB target group name used by CodeDeploy for traffic control during deployments."
  type        = string
}

variable "rollback_alarm_names" {
  description = "CloudWatch alarm names monitored by CodeDeploy for automatic rollback."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to CodeDeploy resources."
  type        = map(string)
}
