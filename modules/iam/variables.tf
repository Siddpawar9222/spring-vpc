variable "ec2_iam_role_name" {
  description = "Name of the IAM role attached to private EC2 instances."
  type        = string
}

variable "ec2_instance_profile_name" {
  description = "Name of the EC2 instance profile wrapping the EC2 IAM role."
  type        = string
}

variable "deployment_bucket_arn" {
  description = "ARN of the S3 bucket holding deployment artifacts."
  type        = string
}

variable "deployment_artifact_prefix" {
  description = "Object key prefix inside deployment_bucket_arn allowed for EC2 read access."
  type        = string
}

variable "aws_region" {
  description = "AWS region for IAM policy ARN construction."
  type        = string
}

variable "rds_master_user_secret_arn" {
  description = "ARN of the RDS-managed Secrets Manager secret for database credentials."
  type        = string
}

variable "cloudwatch_log_group_names" {
  description = "List of CloudWatch Log Group names that the EC2 CloudWatch Agent can write to."
  type        = list(string)
}

variable "tags" {
  description = "Tags applied to IAM resources."
  type        = map(string)
}
