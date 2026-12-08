# Module: github_deploy
# Purpose: Role that GitHub Actions assumes through OIDC to deploy the backend. No stored AWS keys.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

# The provider is created once per account by the bootstrap stack. Its ARN is predictable, so it is built here and a
# plan does not depend on bootstrap having run.
locals {
  oidc_provider_arn = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/token.actions.githubusercontent.com"
}

data "aws_iam_policy_document" "trust" {
  statement {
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

    # Only jobs of this repository that run in this GitHub environment.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["${var.repository_subject}:environment:${var.environment}"]
    }
  }
}

resource "aws_iam_role" "this" {
  name                 = "${var.name}-github-deploy"
  assume_role_policy   = data.aws_iam_policy_document.trust.json
  max_session_duration = 3600
}

data "aws_iam_policy_document" "deploy" {
  statement {
    sid       = "RegistryLogin"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"] # This action does not support resource-level permissions.
  }

  statement {
    sid = "PushImage"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:CompleteLayerUpload",
      "ecr:DescribeImages",
      "ecr:InitiateLayerUpload",
      "ecr:PutImage",
      "ecr:UploadLayerPart",
    ]
    resources = [var.ecr_repository_arn]
  }

  dynamic "statement" {
    for_each = var.ec2 == null ? [] : [var.ec2]

    content {
      sid       = "RunDeployDocument"
      actions   = ["ssm:SendCommand"]
      resources = [statement.value.document_arn, statement.value.instance_arn]
    }
  }

  dynamic "statement" {
    for_each = var.ec2 == null ? [] : [1]

    content {
      sid       = "ReadCommandResult"
      actions   = ["ssm:GetCommandInvocation"]
      resources = ["*"] # This action does not support resource-level permissions.
    }
  }

  dynamic "statement" {
    for_each = var.ecs == null ? [] : [1]

    content {
      sid       = "TaskDefinitions"
      actions   = ["ecs:DescribeTaskDefinition", "ecs:RegisterTaskDefinition"]
      resources = ["*"] # Task definitions cannot be scoped before they are registered.
    }
  }

  dynamic "statement" {
    for_each = var.ecs == null ? [] : [var.ecs]

    content {
      sid       = "UpdateServices"
      actions   = ["ecs:DescribeServices", "ecs:UpdateService"]
      resources = statement.value.service_arns
    }
  }

  dynamic "statement" {
    for_each = var.ecs == null ? [] : [var.ecs]

    content {
      sid       = "PassTaskRoles"
      actions   = ["iam:PassRole"]
      resources = statement.value.role_arns

      condition {
        test     = "StringEquals"
        variable = "iam:PassedToService"
        values   = ["ecs-tasks.amazonaws.com"]
      }
    }
  }
}

resource "aws_iam_role_policy" "deploy" {
  name   = "deploy"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.deploy.json
}
