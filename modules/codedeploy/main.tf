resource "aws_codedeploy_app" "backend" {
  name             = var.backend_app_name
  compute_platform = "Server"

  tags = merge(var.tags, {
    Name = var.backend_app_name
  })
}

resource "aws_codedeploy_app" "frontend" {
  name             = var.frontend_app_name
  compute_platform = "Server"

  tags = merge(var.tags, {
    Name = var.frontend_app_name
  })
}

resource "aws_codedeploy_deployment_group" "backend" {
  app_name               = aws_codedeploy_app.backend.name
  deployment_group_name  = var.backend_deployment_group_name
  service_role_arn       = var.codedeploy_service_role_arn
  deployment_config_name = "CodeDeployDefault.OneAtATime"

  deployment_style {
    deployment_option = "WITHOUT_TRAFFIC_CONTROL"
    deployment_type   = "IN_PLACE"
  }

  # Target the existing EC2 instance by tags; compatible with adding autoscaling_groups later.
  ec2_tag_set {
    ec2_tag_filter {
      key   = "Name"
      type  = "KEY_AND_VALUE"
      value = var.target_ec2_name_tag
    }

    ec2_tag_filter {
      key   = "Environment"
      type  = "KEY_AND_VALUE"
      value = var.target_ec2_env_tag
    }
  }

  auto_rollback_configuration {
    enabled = true
    events  = ["DEPLOYMENT_FAILURE", "DEPLOYMENT_STOP_ON_ALARM"]
  }

  dynamic "alarm_configuration" {
    for_each = length(var.rollback_alarm_names) > 0 ? [1] : []
    content {
      alarms  = var.rollback_alarm_names
      enabled = true
    }
  }

  tags = merge(var.tags, {
    Name = var.backend_deployment_group_name
  })
}

resource "aws_codedeploy_deployment_group" "frontend" {
  app_name               = aws_codedeploy_app.frontend.name
  deployment_group_name  = var.frontend_deployment_group_name
  service_role_arn       = var.codedeploy_service_role_arn
  deployment_config_name = "CodeDeployDefault.OneAtATime"

  deployment_style {
    deployment_option = "WITHOUT_TRAFFIC_CONTROL"
    deployment_type   = "IN_PLACE"
  }

  ec2_tag_set {
    ec2_tag_filter {
      key   = "Name"
      type  = "KEY_AND_VALUE"
      value = var.target_ec2_name_tag
    }

    ec2_tag_filter {
      key   = "Environment"
      type  = "KEY_AND_VALUE"
      value = var.target_ec2_env_tag
    }
  }

  auto_rollback_configuration {
    enabled = true
    events  = ["DEPLOYMENT_FAILURE", "DEPLOYMENT_STOP_ON_ALARM"]
  }

  dynamic "alarm_configuration" {
    for_each = length(var.rollback_alarm_names) > 0 ? [1] : []
    content {
      alarms  = var.rollback_alarm_names
      enabled = true
    }
  }

  tags = merge(var.tags, {
    Name = var.frontend_deployment_group_name
  })
}
