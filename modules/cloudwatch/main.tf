# -----------------------------------------------------------------------------
# CloudWatch Log Groups (30-day retention for cost control)
# -----------------------------------------------------------------------------
resource "aws_cloudwatch_log_group" "ec2_system" {
  name              = "/production/ec2/system"
  retention_in_days = var.log_retention_days

  tags = merge(var.tags, {
    Name = "production-ec2-system-logs"
  })
}

resource "aws_cloudwatch_log_group" "spring_boot" {
  name              = "/production/app/spring-boot"
  retention_in_days = var.log_retention_days

  tags = merge(var.tags, {
    Name = "production-spring-boot-logs"
  })
}

resource "aws_cloudwatch_log_group" "nginx_access" {
  name              = "/production/nginx/access"
  retention_in_days = var.log_retention_days

  tags = merge(var.tags, {
    Name = "production-nginx-access-logs"
  })
}

resource "aws_cloudwatch_log_group" "nginx_error" {
  name              = "/production/nginx/error"
  retention_in_days = var.log_retention_days

  tags = merge(var.tags, {
    Name = "production-nginx-error-logs"
  })
}

resource "aws_cloudwatch_log_group" "codedeploy_agent" {
  name              = "/production/codedeploy/agent"
  retention_in_days = var.log_retention_days

  tags = merge(var.tags, {
    Name = "production-codedeploy-agent-logs"
  })
}

# -----------------------------------------------------------------------------
# SNS Topic for Operational Alerts (subscribe email via console or tfvars)
# -----------------------------------------------------------------------------
resource "aws_sns_topic" "alerts" {
  name = "${var.name_prefix}-ops-alerts"

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-ops-alerts"
  })
}

# -----------------------------------------------------------------------------
# CloudWatch Alarms (EC2 & RDS)
# -----------------------------------------------------------------------------
resource "aws_cloudwatch_metric_alarm" "ec2_status_check" {
  alarm_name          = "${var.name_prefix}-ec2-status-check-failed"
  alarm_description   = "Triggers when EC2 instance status check fails."
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "StatusCheckFailed"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Maximum"
  threshold           = 1
  treat_missing_data  = "breaching"

  dimensions = {
    AutoScalingGroupName = var.autoscaling_group_name
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
  ok_actions    = [aws_sns_topic.alerts.arn]

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "ec2_cpu_high" {
  alarm_name          = "${var.name_prefix}-ec2-high-cpu"
  alarm_description   = "Triggers when EC2 CPU utilization exceeds 80% for 10 minutes."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80

  dimensions = {
    AutoScalingGroupName = var.autoscaling_group_name
  }

  alarm_actions = [aws_sns_topic.alerts.arn]

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "rds_cpu_high" {
  alarm_name          = "${var.name_prefix}-rds-high-cpu"
  alarm_description   = "Triggers when RDS CPU utilization exceeds 80% for 10 minutes."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 80

  dimensions = {
    DBInstanceIdentifier = var.rds_identifier
  }

  alarm_actions = [aws_sns_topic.alerts.arn]

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "rds_low_storage" {
  alarm_name          = "${var.name_prefix}-rds-low-free-storage"
  alarm_description   = "Triggers when RDS free storage drops below 2 GiB."
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "FreeStorageSpace"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 2147483648 # 2 GiB in bytes

  dimensions = {
    DBInstanceIdentifier = var.rds_identifier
  }

  alarm_actions = [aws_sns_topic.alerts.arn]

  tags = var.tags
}
