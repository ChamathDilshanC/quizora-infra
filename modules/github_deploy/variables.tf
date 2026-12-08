# Module: github_deploy
# Purpose: Inputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

variable "name" {
  description = "Prefix for resource names."
  type        = string
}

variable "environment" {
  description = "GitHub environment allowed to deploy."
  type        = string
}

variable "repository_subject" {
  description = <<-EOT
    Repository part of the OIDC subject, in the immutable form GitHub uses for new repositories
    (repo:OWNER@OWNER_ID/REPO@REPO_ID). Check with:
    gh api repos/OWNER/REPO/actions/oidc/customization/sub
  EOT
  type        = string

  validation {
    condition     = startswith(var.repository_subject, "repo:") && !strcontains(var.repository_subject, "*")
    error_message = "Use the exact repository subject; wildcards are not allowed."
  }
}

variable "ecr_repository_arn" {
  description = "Repository the role may push to."
  type        = string
}

variable "ec2" {
  description = "Set for a single-server deployment."
  type = object({
    document_arn = string
    instance_arn = string
  })
  default = null
}

variable "ecs" {
  description = "Set for an ECS deployment."
  type = object({
    service_arns = list(string)
    role_arns    = list(string)
  })
  default = null
}
