data "aws_iam_policy_document" "codedeploy_assume_role" {
  statement {
    sid     = "AllowCodeDeployAssumeRole"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["codedeploy.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "codedeploy" {
  name               = var.codedeploy_service_role_name
  description        = "Service role assumed by AWS CodeDeploy to manage EC2 and future ASG deployments."
  assume_role_policy = data.aws_iam_policy_document.codedeploy_assume_role.json

  tags = merge(var.tags, {
    Name = var.codedeploy_service_role_name
  })
}

resource "aws_iam_role_policy_attachment" "codedeploy_service_role" {
  role       = aws_iam_role.codedeploy.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSCodeDeployRole"
}
