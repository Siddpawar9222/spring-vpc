# Phase 3: Resolve latest official Ubuntu 24.04 LTS AMI via AWS SSM public parameter
data "aws_ssm_parameter" "ubuntu_24_04" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

locals {
  rds_env_header = <<-EOT
    #!/usr/bin/env bash
    export RDS_SECRET_ARN="${var.rds_secret_arn}"
    export RDS_ENDPOINT="${var.rds_endpoint}"
    export RDS_DB_NAME="${var.rds_db_name}"
  EOT

  rendered_user_data = replace(file(var.user_data_path), "#!/usr/bin/env bash", local.rds_env_header)
}

# Phase 3: Reusable EC2 Launch Template
resource "aws_launch_template" "app" {
  name_prefix   = "${var.name_prefix}-app-lt-"
  image_id      = data.aws_ssm_parameter.ubuntu_24_04.value
  instance_type = var.ec2_instance_type

  iam_instance_profile {
    name = var.iam_instance_profile
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = var.vpc_security_group_ids
  }

  block_device_mappings {
    device_name = "/dev/sda1"

    ebs {
      volume_size           = var.ec2_root_volume_size
      volume_type           = var.ec2_root_volume_type
      encrypted             = true
      delete_on_termination = true
    }
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  user_data = base64encode(local.rendered_user_data)

  tag_specifications {
    resource_type = "instance"
    tags = merge(var.tags, {
      Name = var.ec2_instance_name
    })
  }

  tag_specifications {
    resource_type = "volume"
    tags = merge(var.tags, {
      Name = "${var.ec2_instance_name}-root"
    })
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-app-lt"
  })
}

# Phase 4: Auto Scaling Group across private application subnets in both AZs
resource "aws_autoscaling_group" "app" {
  name                      = "${var.name_prefix}-app-asg"
  vpc_zone_identifier       = var.private_subnet_ids
  min_size                  = var.asg_min_size
  desired_capacity          = var.asg_desired_capacity
  max_size                  = var.asg_max_size
  target_group_arns         = [var.target_group_arn]
  health_check_type         = var.asg_health_check_type
  health_check_grace_period = var.asg_health_check_grace_period
  default_instance_warmup   = var.asg_instance_warmup

  launch_template {
    id      = aws_launch_template.app.id
    version = aws_launch_template.app.latest_version
  }

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 50
      instance_warmup        = var.asg_instance_warmup
    }
  }

  tag {
    key                 = "Name"
    value               = var.ec2_instance_name
    propagate_at_launch = true
  }

  dynamic "tag" {
    for_each = var.tags
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }
}

# Phase 6: Target Tracking Scaling Policy (ASGAverageCPUUtilization = 60%)
resource "aws_autoscaling_policy" "cpu_target_tracking" {
  name                      = "${var.name_prefix}-app-cpu-target-tracking"
  autoscaling_group_name    = aws_autoscaling_group.app.name
  policy_type               = "TargetTrackingScaling"
  estimated_instance_warmup = var.asg_instance_warmup

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = var.asg_target_cpu
  }
}
