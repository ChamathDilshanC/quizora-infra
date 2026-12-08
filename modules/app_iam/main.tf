# Module: app_iam
# Purpose: Least-privilege policy for what the backend itself does: its bucket, queues and models.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

data "aws_region" "current" {}

locals {
  partition   = data.aws_partition.current.partition
  region      = data.aws_region.current.region
  account     = data.aws_caller_identity.current.account_id
  profile_arn = "arn:${local.partition}:bedrock:${local.region}:${local.account}:inference-profile/global.${var.llm_model_id}"
}

data "aws_iam_policy_document" "this" {
  statement {
    sid       = "UserUploads"
    actions   = ["s3:GetObject", "s3:PutObject"]
    resources = ["${var.bucket_arn}/users/*"]
  }

  # Without this S3 answers 403 instead of 404 for a missing object, and the API could not tell the user that the
  # upload never arrived.
  statement {
    sid       = "DetectMissingUploads"
    actions   = ["s3:ListBucket"]
    resources = [var.bucket_arn]
  }

  statement {
    sid = "Jobs"
    actions = [
      "sqs:SendMessage",
      "sqs:ReceiveMessage",
      "sqs:DeleteMessage",
      "sqs:ChangeMessageVisibility",
      "sqs:GetQueueAttributes",
    ]
    resources = var.queue_arns
  }

  statement {
    sid       = "Embeddings"
    actions   = ["bedrock:InvokeModel"]
    resources = ["arn:${local.partition}:bedrock:${local.region}::foundation-model/${var.embedding_model_id}"]
  }

  # Global cross-Region inference needs the profile, the regional model and the global model, per AWS documentation.
  statement {
    sid       = "InferenceProfile"
    actions   = ["bedrock:InvokeModel"]
    resources = [local.profile_arn]

    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = [local.region]
    }
  }

  statement {
    sid       = "RegionalModelThroughProfile"
    actions   = ["bedrock:InvokeModel"]
    resources = ["arn:${local.partition}:bedrock:${local.region}::foundation-model/${var.llm_model_id}"]

    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = [local.region]
    }

    condition {
      test     = "StringEquals"
      variable = "bedrock:InferenceProfileArn"
      values   = [local.profile_arn]
    }
  }

  statement {
    sid       = "GlobalModelThroughProfile"
    actions   = ["bedrock:InvokeModel"]
    resources = ["arn:${local.partition}:bedrock:::foundation-model/${var.llm_model_id}"]

    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = ["unspecified"]
    }

    condition {
      test     = "StringEquals"
      variable = "bedrock:InferenceProfileArn"
      values   = [local.profile_arn]
    }
  }
}

resource "aws_iam_policy" "this" {
  name        = "${var.name}-app"
  description = "Runtime permissions of the Quizora backend."
  policy      = data.aws_iam_policy_document.this.json
}
