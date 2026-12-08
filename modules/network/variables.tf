# Module: network
# Purpose: Inputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

variable "name" {
  description = "Prefix for resource names, e.g. quizora-dev."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 range of the VPC (a /16)."
  type        = string
  default     = "10.20.0.0/16"
}
