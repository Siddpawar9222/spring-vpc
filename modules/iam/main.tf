data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    sid     = "AllowEC2AssumeRole"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ec2" {
  name               = var.ec2_iam_role_name
  description        = "IAM role for private Spring Boot EC2 instances (SSM Session Manager and S3 deployment artifact read)."
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = merge(var.tags, {
    Name = var.ec2_iam_role_name
  })
}

resource "aws_iam_role_policy_attachment" "ec2_ssm_core" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

data "aws_iam_policy_document" "s3_deployment_read" {
  statement {
    sid    = "AllowListDeploymentBucket"
    effect = "Allow"
    actions = [
      "s3:ListBucket"
    ]
    resources = [
      var.deployment_bucket_arn
    ]
  }

  statement {
    sid    = "AllowReadDeploymentArtifacts"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:GetObjectVersion"
    ]
    resources = [
      "${var.deployment_bucket_arn}/${var.deployment_artifact_prefix}"
    ]
  }
}

resource "aws_iam_policy" "s3_deployment_read" {
  name        = "${var.ec2_iam_role_name}-s3-deployment-read"
  description = "Least-privilege read-only access to the Spring Boot S3 deployment bucket."
  policy      = data.aws_iam_policy_document.s3_deployment_read.json

  tags = merge(var.tags, {
    Name = "${var.ec2_iam_role_name}-s3-deployment-read"
  })
}

resource "aws_iam_role_policy_attachment" "ec2_s3_deployment_read" {
  role       = aws_iam_role.ec2.name
  policy_arn = aws_iam_policy.s3_deployment_read.arn
}

# Least-privilege Secrets Manager read access for RDS-managed PostgreSQL credentials.
data "aws_iam_policy_document" "rds_secret_read" {
  statement {
    sid    = "AllowReadRDSSecret"
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret"
    ]
    resources = [
      var.rds_master_user_secret_arn
    ]
  }
}

resource "aws_iam_policy" "rds_secret_read" {
  name        = "${var.ec2_iam_role_name}-rds-secret-read"
  description = "Least-privilege read access to the RDS-managed PostgreSQL secret in Secrets Manager."
  policy      = data.aws_iam_policy_document.rds_secret_read.json

  tags = merge(var.tags, {
    Name = "${var.ec2_iam_role_name}-rds-secret-read"
  })
}

resource "aws_iam_role_policy_attachment" "ec2_rds_secret_read" {
  role       = aws_iam_role.ec2.name
  policy_arn = aws_iam_policy.rds_secret_read.arn
}

data "aws_caller_identity" "current" {}

# Least-privilege CloudWatch Logs shipping for CloudWatch Agent.
data "aws_iam_policy_document" "cloudwatch_logs_write" {
  statement {
    sid    = "AllowWriteApplicationLogs"
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogStreams"
    ]
    resources = [
      for name in var.cloudwatch_log_group_names :
      "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:${name}:*"
    ]
  }
}

resource "aws_iam_policy" "cloudwatch_logs_write" {
  name        = "${var.ec2_iam_role_name}-cloudwatch-logs-write"
  description = "Least-privilege CloudWatch Logs write permissions for EC2, Nginx, Spring Boot, and CodeDeploy logs."
  policy      = data.aws_iam_policy_document.cloudwatch_logs_write.json

  tags = merge(var.tags, {
    Name = "${var.ec2_iam_role_name}-cloudwatch-logs-write"
  })
}

resource "aws_iam_role_policy_attachment" "ec2_cloudwatch_logs_write" {
  role       = aws_iam_role.ec2.name
  policy_arn = aws_iam_policy.cloudwatch_logs_write.arn
}

resource "aws_iam_instance_profile" "ec2" {
  name = var.ec2_instance_profile_name
  role = aws_iam_role.ec2.name

  tags = merge(var.tags, {
    Name = var.ec2_instance_profile_name
  })
}
