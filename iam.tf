# -----------------------------------------------------------------------------
# EC2 IAM Role and Instance Profile
# -----------------------------------------------------------------------------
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

# AWS-managed policy for Session Manager access without opening SSH ports.
resource "aws_iam_role_policy_attachment" "ec2_ssm_core" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Custom least-privilege policy to read deployment artifacts from the designated S3 bucket.
data "aws_iam_policy_document" "s3_deployment_read" {
  statement {
    sid    = "AllowListDeploymentBucket"
    effect = "Allow"
    actions = [
      "s3:ListBucket"
    ]
    resources = [
      aws_s3_bucket.deployment_artifacts.arn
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
      "${aws_s3_bucket.deployment_artifacts.arn}/${var.deployment_artifact_prefix}"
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

# Instance profile wraps the IAM role so it can be attached to EC2 instances.
resource "aws_iam_instance_profile" "ec2" {
  name = var.ec2_instance_profile_name
  role = aws_iam_role.ec2.name

  tags = merge(var.tags, {
    Name = var.ec2_instance_profile_name
  })
}
