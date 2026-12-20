data "aws_caller_identity" "current" {}

resource "aws_iam_openid_connect_provider" "github" {
  count = var.create_github_oidc_provider ? 1 : 0

  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1", "1c58a3a8518e8759bf075b76b750d4f2df264fcd"]

  tags = merge(var.tags, {
    Name = "github-actions-oidc-provider"
  })
}

data "aws_iam_openid_connect_provider" "existing_github" {
  count = var.create_github_oidc_provider ? 0 : 1
  url   = "https://token.actions.githubusercontent.com"
}

locals {
  oidc_provider_arn = var.create_github_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : data.aws_iam_openid_connect_provider.existing_github[0].arn
  account_id        = data.aws_caller_identity.current.account_id
}

# -----------------------------------------------------------------------------
# Backend GitHub Actions OIDC Role
# -----------------------------------------------------------------------------
data "aws_iam_policy_document" "github_backend_assume" {
  statement {
    sid     = "AllowGitHubBackendOIDC"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values = distinct([
        "repo:${var.github_org}/${var.github_backend_repo}:ref:refs/heads/${var.github_deploy_branch}",
        "repo:${var.github_org}@*/${var.github_backend_repo}@*:ref:refs/heads/${var.github_deploy_branch}",
        "repo:${lower(var.github_org)}/${lower(var.github_backend_repo)}:ref:refs/heads/${var.github_deploy_branch}",
        "repo:${lower(var.github_org)}@*/${lower(var.github_backend_repo)}@*:ref:refs/heads/${var.github_deploy_branch}"
      ])
    }
  }
}

resource "aws_iam_role" "github_backend" {
  name               = "${var.role_name_prefix}-github-backend-deploy"
  description        = "OIDC role for GitHub Actions backend repository deployments."
  assume_role_policy = data.aws_iam_policy_document.github_backend_assume.json

  tags = merge(var.tags, {
    Name = "${var.role_name_prefix}-github-backend-deploy"
  })
}

data "aws_iam_policy_document" "github_backend_deploy" {
  statement {
    sid    = "AllowBackendS3Upload"
    effect = "Allow"
    actions = [
      "s3:PutObject",
      "s3:GetObject"
    ]
    resources = [
      "${var.deployment_bucket_arn}/backend/releases/*"
    ]
  }

  statement {
    sid       = "AllowListDeploymentBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [var.deployment_bucket_arn]
    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["backend/releases/*"]
    }
  }

  statement {
    sid    = "AllowBackendCodeDeploy"
    effect = "Allow"
    actions = [
      "codedeploy:RegisterApplicationRevision",
      "codedeploy:GetApplicationRevision",
      "codedeploy:CreateDeployment",
      "codedeploy:GetDeployment",
      "codedeploy:GetDeploymentConfig"
    ]
    resources = [
      "arn:aws:codedeploy:${var.aws_region}:${local.account_id}:application:${var.backend_app_name}",
      var.backend_deployment_group_arn,
      "arn:aws:codedeploy:${var.aws_region}:${local.account_id}:deploymentconfig:CodeDeployDefault.OneAtATime"
    ]
  }
}

resource "aws_iam_policy" "github_backend_deploy" {
  name        = "${var.role_name_prefix}-github-backend-deploy-policy"
  description = "Least-privilege S3 upload and CodeDeploy permissions for backend GitHub Actions."
  policy      = data.aws_iam_policy_document.github_backend_deploy.json

  tags = merge(var.tags, {
    Name = "${var.role_name_prefix}-github-backend-deploy-policy"
  })
}

resource "aws_iam_role_policy_attachment" "github_backend_deploy" {
  role       = aws_iam_role.github_backend.name
  policy_arn = aws_iam_policy.github_backend_deploy.arn
}

# -----------------------------------------------------------------------------
# Frontend GitHub Actions OIDC Role
# -----------------------------------------------------------------------------
data "aws_iam_policy_document" "github_frontend_assume" {
  statement {
    sid     = "AllowGitHubFrontendOIDC"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values = distinct([
        "repo:${var.github_org}/${var.github_frontend_repo}:ref:refs/heads/${var.github_deploy_branch}",
        "repo:${var.github_org}@*/${var.github_frontend_repo}@*:ref:refs/heads/${var.github_deploy_branch}",
        "repo:${lower(var.github_org)}/${lower(var.github_frontend_repo)}:ref:refs/heads/${var.github_deploy_branch}",
        "repo:${lower(var.github_org)}@*/${lower(var.github_frontend_repo)}@*:ref:refs/heads/${var.github_deploy_branch}"
      ])
    }
  }
}

resource "aws_iam_role" "github_frontend" {
  name               = "${var.role_name_prefix}-github-frontend-deploy"
  description        = "OIDC role for GitHub Actions frontend repository deployments."
  assume_role_policy = data.aws_iam_policy_document.github_frontend_assume.json

  tags = merge(var.tags, {
    Name = "${var.role_name_prefix}-github-frontend-deploy"
  })
}

data "aws_iam_policy_document" "github_frontend_deploy" {
  statement {
    sid    = "AllowFrontendS3Upload"
    effect = "Allow"
    actions = [
      "s3:PutObject",
      "s3:GetObject"
    ]
    resources = [
      "${var.deployment_bucket_arn}/frontend/releases/*"
    ]
  }

  statement {
    sid       = "AllowListDeploymentBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [var.deployment_bucket_arn]
    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["frontend/releases/*"]
    }
  }

  statement {
    sid    = "AllowFrontendCodeDeploy"
    effect = "Allow"
    actions = [
      "codedeploy:RegisterApplicationRevision",
      "codedeploy:GetApplicationRevision",
      "codedeploy:CreateDeployment",
      "codedeploy:GetDeployment",
      "codedeploy:GetDeploymentConfig"
    ]
    resources = [
      "arn:aws:codedeploy:${var.aws_region}:${local.account_id}:application:${var.frontend_app_name}",
      var.frontend_deployment_group_arn,
      "arn:aws:codedeploy:${var.aws_region}:${local.account_id}:deploymentconfig:CodeDeployDefault.OneAtATime"
    ]
  }
}

resource "aws_iam_policy" "github_frontend_deploy" {
  name        = "${var.role_name_prefix}-github-frontend-deploy-policy"
  description = "Least-privilege S3 upload and CodeDeploy permissions for frontend GitHub Actions."
  policy      = data.aws_iam_policy_document.github_frontend_deploy.json

  tags = merge(var.tags, {
    Name = "${var.role_name_prefix}-github-frontend-deploy-policy"
  })
}

resource "aws_iam_role_policy_attachment" "github_frontend_deploy" {
  role       = aws_iam_role.github_frontend.name
  policy_arn = aws_iam_policy.github_frontend_deploy.arn
}
