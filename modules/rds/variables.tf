# Module: rds
# Purpose: Inputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

variable "name" {
  description = "Prefix for resource names."
  type        = string
}

variable "vpc_id" {
  description = "VPC of the database."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnets in at least two availability zones."
  type        = list(string)
}

variable "app_security_group_id" {
  description = "Security group allowed to connect."
  type        = string
}

variable "password_parameter_name" {
  description = "Name of the SecureString parameter that receives the database password."
  type        = string
}

variable "password_version" {
  description = "Increase to generate a new password; redeploy the application afterwards."
  type        = number
  default     = 1
}

variable "engine_version" {
  description = "PostgreSQL major version."
  type        = string
  default     = "17"
}

variable "instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t4g.micro"
}

variable "multi_az" {
  description = "Keep a standby in a second zone."
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Block deletion of the instance."
  type        = bool
  default     = true
}
