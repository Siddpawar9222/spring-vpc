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

resource "aws_iam_instance_profile" "ec2" {
  name = var.ec2_instance_profile_name
  role = aws_iam_role.ec2.name

  tags = merge(var.tags, {
    Name = var.ec2_instance_profile_name
  })
}
