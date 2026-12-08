# Environment: dev
# Purpose: Low-cost single-server environment. No load balancer, NAT gateway or RDS.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

locals {
  environment = "dev"
  name        = "quizora-dev"
}

module "network" {
  source = "../../modules/network"

  name = local.name
}

module "storage" {
  source = "../../modules/storage"

  name         = local.name
  cors_origins = var.frontend_origins
}

module "queue" {
  source = "../../modules/queue"

  name = local.name
}

module "auth" {
  source = "../../modules/auth"

  name                = local.name
  domain_prefix       = var.cognito_domain_prefix
  callback_urls       = var.auth_callback_urls
  logout_urls         = var.auth_logout_urls
  deletion_protection = false
}

module "ecr" {
  source = "../../modules/ecr"

  name         = local.name
  force_delete = true
}

module "app_iam" {
  source = "../../modules/app_iam"

  name       = local.name
  bucket_arn = module.storage.bucket_arn
  queue_arns = module.queue.queue_arns
}

module "server" {
  source = "../../modules/ec2_app"

  name               = local.name
  environment        = local.environment
  vpc_id             = module.network.vpc_id
  subnet_id          = module.network.public_subnet_ids[0]
  instance_type      = var.instance_type
  domain_name        = var.domain_name
  app_policy_arn     = module.app_iam.policy_arn
  bucket_name        = module.storage.bucket_name
  bucket_arn         = module.storage.bucket_arn
  ecr_repository_url = module.ecr.repository_url
  ecr_repository_arn = module.ecr.repository_arn

  app_environment = {
    JWT_ISSUER_URI         = module.auth.issuer_uri
    JWT_CLIENT_ID          = module.auth.client_id
    CORS_ALLOWED_ORIGINS   = join(",", var.frontend_origins)
    S3_BUCKET              = module.storage.bucket_name
    SQS_INGEST_QUEUE_URL   = module.queue.ingest_queue_url
    SQS_GENERATE_QUEUE_URL = module.queue.generate_queue_url
    AI_PROVIDER            = "bedrock"
    LLM_MODEL              = module.app_iam.llm_inference_profile_id
    EMBEDDING_MODEL        = module.app_iam.embedding_model_id
  }
}

module "github_deploy" {
  source = "../../modules/github_deploy"

  name               = local.name
  environment        = local.environment
  repository_subject = var.backend_repository_subject
  ecr_repository_arn = module.ecr.repository_arn

  ec2 = {
    document_arn = module.server.deploy_document_arn
    instance_arn = module.server.instance_arn
  }
}

module "monitoring" {
  source = "../../modules/monitoring"

  name                    = local.name
  alert_email             = var.alert_email
  monthly_budget_usd      = var.monthly_budget_usd
  dead_letter_queue_names = module.queue.dead_letter_queue_names
  instance_ids            = { server = module.server.instance_id }
}
