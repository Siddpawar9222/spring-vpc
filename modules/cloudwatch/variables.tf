variable "name_prefix" {
  description = "Prefix for CloudWatch alarms and SNS topic."
  type        = string
}

variable "log_retention_days" {
  description = "Number of days to retain logs in CloudWatch Log Groups."
  type        = number
  default     = 30
}

variable "autoscaling_group_name" {
  description = "Auto Scaling Group name monitored by CloudWatch alarms."
  type        = string
}

variable "rds_identifier" {
  description = "RDS DB instance identifier monitored by CloudWatch alarms."
  type        = string
}

variable "tags" {
  description = "Tags applied to CloudWatch and SNS resources."
  type        = map(string)
}
