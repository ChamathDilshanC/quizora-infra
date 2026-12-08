# Module: ec2_app
# Purpose: One server running the backend, Postgres, Redis and a TLS proxy with Docker Compose.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

data "aws_region" "current" {}

data "aws_ssm_parameter" "ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

data "aws_subnet" "this" {
  id = var.subnet_id
}

locals {
  region         = data.aws_region.current.region
  partition      = data.aws_partition.current.partition
  account        = data.aws_caller_identity.current.account_id
  parameter_path = "/quizora/${var.environment}/app"
  parameter_arn  = "arn:${local.partition}:ssm:${local.region}:${local.account}:parameter${local.parameter_path}"
  site_address   = var.domain_name != "" ? var.domain_name : "${replace(aws_eip.this.public_ip, ".", "-")}.sslip.io"

  parameters = merge(var.app_environment, {
    AWS_REGION   = local.region
    SITE_ADDRESS = local.site_address
  })
}

# ---- Network -------------------------------------------------------------------------------------------------------

resource "aws_security_group" "this" {
  name        = "${var.name}-app"
  description = "HTTP and HTTPS only; administration goes through Session Manager"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "web" {
  #checkov:skip=CKV_AWS_260:Port 80 only redirects to HTTPS and answers certificate challenges.
  for_each = toset(["80", "443"])

  security_group_id = aws_security_group.this.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = tonumber(each.key)
  to_port           = tonumber(each.key)
  description       = "Public web traffic"
}

resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.this.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "AWS APIs, image pulls and certificate issuance"
}

resource "aws_eip" "this" {
  domain = "vpc"

  tags = { Name = var.name }
}

# ---- Identity ------------------------------------------------------------------------------------------------------

data "aws_iam_policy_document" "assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = "${var.name}-server"
  assume_role_policy = data.aws_iam_policy_document.assume.json
}

resource "aws_iam_role_policy_attachment" "session_manager" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:${local.partition}:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "app" {
  role       = aws_iam_role.this.name
  policy_arn = var.app_policy_arn
}

data "aws_iam_policy_document" "server" {
  statement {
    sid       = "RegistryLogin"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"] # This action does not support resource-level permissions.
  }

  statement {
    sid       = "PullImage"
    actions   = ["ecr:BatchCheckLayerAvailability", "ecr:BatchGetImage", "ecr:GetDownloadUrlForLayer"]
    resources = [var.ecr_repository_arn]
  }

  statement {
    sid       = "ReadOperationsFiles"
    actions   = ["s3:GetObject"]
    resources = ["${var.bucket_arn}/ops/${var.environment}/*"]
  }

  statement {
    sid       = "WriteBackups"
    actions   = ["s3:PutObject"]
    resources = ["${var.bucket_arn}/backups/${var.environment}/*"]
  }

  statement {
    sid       = "ReadOwnParameters"
    actions   = ["ssm:GetParametersByPath"]
    resources = [local.parameter_arn, "${local.parameter_arn}/*"]
  }

  # AmazonSSMManagedInstanceCore allows reading every parameter in the account; take that back.
  statement {
    sid     = "DenyOtherParameters"
    effect  = "Deny"
    actions = ["ssm:GetParameter", "ssm:GetParameters", "ssm:GetParametersByPath"]
    not_resources = [
      local.parameter_arn,
      "${local.parameter_arn}/*",
      "arn:${local.partition}:ssm:${local.region}::parameter/aws/*",
    ]
  }

  statement {
    sid       = "WriteLogs"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.this.arn}:*"]
  }
}

resource "aws_iam_role_policy" "server" {
  name   = "server"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.server.json
}

resource "aws_iam_instance_profile" "this" {
  name = "${var.name}-server"
  role = aws_iam_role.this.name
}

# ---- Configuration, secrets, logs and operations files -------------------------------------------------------------

resource "aws_cloudwatch_log_group" "this" {
  name              = "/quizora/${var.environment}/app"
  retention_in_days = var.log_retention_days
}

resource "aws_ssm_parameter" "app" {
  for_each = local.parameters

  name  = "${local.parameter_path}/${each.key}"
  type  = "String"
  value = each.value
}

# Ephemeral and write-only: the password is never stored in the Terraform state or plan.
ephemeral "random_password" "database" {
  length  = 40
  special = false
}

resource "aws_ssm_parameter" "database_password" {
  name             = "${local.parameter_path}/DB_PASSWORD"
  type             = "SecureString"
  value_wo         = ephemeral.random_password.database.result
  value_wo_version = 1
}

resource "aws_s3_object" "operations" {
  for_each = fileset("${path.module}/files", "*")

  bucket                 = var.bucket_name
  key                    = "ops/${var.environment}/${each.value}"
  content                = file("${path.module}/files/${each.value}")
  server_side_encryption = "AES256"
}

# The deploy role may run this document and nothing else, and it only accepts an image of our own repository.
resource "aws_ssm_document" "deploy" {
  name            = "${var.name}-deploy"
  document_type   = "Command"
  document_format = "JSON"

  content = jsonencode({
    schemaVersion = "2.2"
    description   = "Deploy one Quizora backend image"
    parameters = {
      image = {
        type           = "String"
        description    = "Image tagged with a full commit SHA"
        allowedPattern = "^${replace(var.ecr_repository_url, ".", "\\.")}:[a-f0-9]{40}$"
      }
    }
    mainSteps = [{
      action = "aws:runShellScript"
      name   = "deploy"
      inputs = {
        timeoutSeconds = "900"
        runCommand     = ["/opt/quizora/deploy.sh '{{ image }}'"]
      }
    }]
  })
}

# ---- Server --------------------------------------------------------------------------------------------------------

resource "aws_ebs_volume" "data" {
  availability_zone = data.aws_subnet.this.availability_zone
  size              = var.data_volume_gb
  type              = "gp3"
  encrypted         = true
  final_snapshot    = true

  tags = { Name = "${var.name}-data" }
}

resource "aws_instance" "this" {
  #checkov:skip=CKV_AWS_88:The single server is the public entry point; only 80 and 443 are open.
  ami                         = data.aws_ssm_parameter.ami.insecure_value
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.this.id]
  iam_instance_profile        = aws_iam_instance_profile.this.name
  associate_public_ip_address = true
  ebs_optimized               = true

  user_data = templatefile("${path.module}/templates/user_data.sh.tftpl", {
    region             = local.region
    environment        = var.environment
    bucket             = var.bucket_name
    parameter_path     = local.parameter_path
    log_group          = aws_cloudwatch_log_group.this.name
    data_volume_serial = replace(aws_ebs_volume.data.id, "-", "")
    compose_version    = var.compose_version
    compose_sha256     = var.compose_sha256
  })

  # IMDSv2 only. The hop limit of 2 lets containers use the instance role.
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 20
    encrypted   = true
  }

  # "standard" cannot run up surplus CPU credit charges.
  credit_specification {
    cpu_credits = "standard"
  }

  tags = { Name = var.name }

  lifecycle {
    # A newer AMI or bootstrap script must not silently replace a running server.
    ignore_changes = [ami, user_data, associate_public_ip_address]
  }

  depends_on = [aws_iam_role_policy.server, aws_s3_object.operations]
}

resource "aws_volume_attachment" "data" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.data.id
  instance_id = aws_instance.this.id
}

resource "aws_eip_association" "this" {
  allocation_id = aws_eip.this.id
  instance_id   = aws_instance.this.id
}
