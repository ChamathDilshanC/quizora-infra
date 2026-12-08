# Module: ecs_app
# Purpose: Inputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

variable "name" {
  description = "Prefix for resource names (at most 28 characters, for the target group name)."
  type        = string

  validation {
    condition     = length(var.name) <= 28
    error_message = "name must be at most 28 characters."
  }
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "vpc_id" {
  description = "VPC of the services."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnets in two zones for the load balancer and tasks."
  type        = list(string)
}

variable "certificate_arn" {
  description = "ACM certificate for the API's domain name, in the same region."
  type        = string
}

variable "initial_image" {
  description = "Image of the first task revision. Later revisions come from the deploy workflow."
  type        = string
}

variable "app_environment" {
  description = "Non-secret environment variables."
  type        = map(string)
}

variable "secret_parameter_arns" {
  description = "Environment variable name to SecureString parameter ARN."
  type        = map(string)
}

variable "app_policy_arn" {
  description = "Runtime policy of the backend (app_iam module)."
  type        = string
}

variable "queue_names" {
  description = "Job queues that drive worker scaling."
  type        = list(string)
}

variable "cpu" {
  description = "Fargate CPU units per task."
  type        = number
  default     = 512
}

variable "memory" {
  description = "Fargate memory (MiB) per task."
  type        = number
  default     = 1024
}

variable "min_tasks" {
  description = "Minimum tasks per service."
  type        = map(number)
  default     = { api = 2, worker = 1 }
}

variable "max_tasks" {
  description = "Maximum tasks per service."
  type        = map(number)
  default     = { api = 4, worker = 3 }
}

variable "log_retention_days" {
  description = "Days to keep application logs."
  type        = number
  default     = 30
}

variable "deletion_protection" {
  description = "Block deletion of the load balancer."
  type        = bool
  default     = true
}
