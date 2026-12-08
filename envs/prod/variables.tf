# Environment: prod
# Purpose: Inputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

variable "region" {
  description = "AWS region. Must offer Titan Text Embeddings V2 and the Claude global inference profile."
  type        = string
  default     = "ap-south-1"
}

variable "frontend_origins" {
  description = "Origins of the web app, without a trailing slash."
  type        = list(string)
}

variable "auth_callback_urls" {
  description = "Sign-in redirect URLs of the web app."
  type        = list(string)
}

variable "auth_logout_urls" {
  description = "Sign-out redirect URLs of the web app."
  type        = list(string)
}

variable "cognito_domain_prefix" {
  description = "Unique prefix of the hosted sign-in domain."
  type        = string
}

variable "backend_repository_subject" {
  description = "GitHub OIDC subject prefix of the backend repository."
  type        = string
  default     = "repo:ChamathDilshanC@150304779/quizora-backend@1489033672"
}

variable "alert_email" {
  description = "Receives alarms and budget warnings."
  type        = string
  default     = ""
}

variable "certificate_arn" {
  description = "ACM certificate for the API domain in the same region."
  type        = string
}

variable "redis_url" {
  description = "rediss:// URL of the managed Redis. Pass it as TF_VAR_redis_url; it is never stored in state."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "redis_url_version" {
  description = "Increase after changing redis_url so the new value is written."
  type        = number
  default     = 1
}

variable "database_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t4g.micro"
}

variable "monthly_budget_usd" {
  description = "Monthly cost budget."
  type        = number
  default     = 150
}
