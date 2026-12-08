# Environment: prod
# Purpose: Highly available environment: Fargate behind a load balancer, RDS Multi-AZ.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

locals {
  environment = "prod"
  name        = "quizora-prod"
}

module "network" {
  source = "../../modules/network"

  name     = local.name
  vpc_cidr = "10.30.0.0/16"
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

  name          = local.name
  domain_prefix = var.cognito_domain_prefix
  callback_urls = var.auth_callback_urls
  logout_urls   = var.auth_logout_urls
}

module "ecr" {
  source = "../../modules/ecr"

  name = local.name
}

module "app_iam" {
  source = "../../modules/app_iam"

  name       = local.name
  bucket_arn = module.storage.bucket_arn
  queue_arns = module.queue.queue_arns
}

# Managed Redis (for example Upstash). The URL contains a password, so it is write-only.
resource "aws_ssm_parameter" "redis_url" {
  name             = "/quizora/${local.environment}/app/REDIS_URL"
  type             = "SecureString"
  value_wo         = var.redis_url
  value_wo_version = var.redis_url_version
}

module "database" {
  source = "../../modules/rds"

  name                    = local.name
  vpc_id                  = module.network.vpc_id
  subnet_ids              = module.network.private_subnet_ids
  app_security_group_id   = module.services.task_security_group_id
  password_parameter_name = "/quizora/${local.environment}/app/DB_PASSWORD"
  instance_class          = var.database_instance_class
}

module "services" {
  source = "../../modules/ecs_app"

  name              = local.name
  environment       = local.environment
  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  certificate_arn   = var.certificate_arn
  initial_image     = "${module.ecr.repository_url}:bootstrap"
  app_policy_arn    = module.app_iam.policy_arn
  queue_names       = module.queue.queue_names

  app_environment = {
    DB_URL                 = module.database.jdbc_url
    DB_USERNAME            = module.database.username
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

  secret_parameter_arns = {
    DB_PASSWORD = module.database.password_parameter_arn
    REDIS_URL   = aws_ssm_parameter.redis_url.arn
  }
}

module "github_deploy" {
  source = "../../modules/github_deploy"

  name               = local.name
  environment        = local.environment
  repository_subject = var.backend_repository_subject
  ecr_repository_arn = module.ecr.repository_arn

  ecs = {
    service_arns = module.services.service_arns
    role_arns    = module.services.role_arns
  }
}

module "monitoring" {
  source = "../../modules/monitoring"

  name                       = local.name
  alert_email                = var.alert_email
  monthly_budget_usd         = var.monthly_budget_usd
  dead_letter_queue_names    = module.queue.dead_letter_queue_names
  load_balancer_arn_suffixes = { api = module.services.load_balancer_arn_suffix }
}
