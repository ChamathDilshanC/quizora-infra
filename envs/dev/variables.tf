# Environment: dev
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

variable "instance_type" {
  description = "Server size."
  type        = string
  default     = "t3.small"
}

variable "domain_name" {
  description = "Your API domain, if you have one. Empty uses <ip>.sslip.io."
  type        = string
  default     = ""
}

variable "monthly_budget_usd" {
  description = "Monthly cost budget."
  type        = number
  default     = 25
}
