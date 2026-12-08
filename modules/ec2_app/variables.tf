# Module: ec2_app
# Purpose: Inputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

variable "name" {
  description = "Prefix for resource names."
  type        = string
}

variable "environment" {
  description = "Environment name, used in parameter paths and object prefixes."
  type        = string
}

variable "vpc_id" {
  description = "VPC of the server."
  type        = string
}

variable "subnet_id" {
  description = "Public subnet of the server."
  type        = string
}

variable "instance_type" {
  description = "x86_64 instance type. The JVM, Postgres and Redis share it, so 2 GiB is the practical minimum."
  type        = string
  default     = "t3.small"
}

variable "data_volume_gb" {
  description = "Size of the volume holding the database."
  type        = number
  default     = 20
}

variable "domain_name" {
  description = "DNS name that already points at the Elastic IP. Empty uses <ip>.sslip.io."
  type        = string
  default     = ""
}

variable "app_environment" {
  description = "Non-secret environment variables of the backend. Values must not be empty or contain quotes."
  type        = map(string)

  validation {
    condition     = alltrue([for v in values(var.app_environment) : v != "" && !strcontains(v, "'")])
    error_message = "Values must be non-empty and must not contain single quotes."
  }
}

variable "app_policy_arn" {
  description = "Runtime policy of the backend (app_iam module)."
  type        = string
}

variable "bucket_name" {
  description = "Data bucket."
  type        = string
}

variable "bucket_arn" {
  description = "Data bucket ARN."
  type        = string
}

variable "ecr_repository_url" {
  description = "Backend image repository URL."
  type        = string
}

variable "ecr_repository_arn" {
  description = "Backend image repository ARN."
  type        = string
}

variable "log_retention_days" {
  description = "Days to keep application logs."
  type        = number
  default     = 14
}

variable "compose_version" {
  description = "Docker Compose plugin version installed on the server."
  type        = string
  default     = "5.8.1"
}

variable "compose_sha256" {
  description = "SHA-256 of docker-compose-linux-x86_64 for compose_version."
  type        = string
  default     = "cf2713394ca63900da5d00e0be12045634cea93a504e1ab2f2ae24eed7f2d359"
}
