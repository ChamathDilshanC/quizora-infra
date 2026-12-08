# Module: auth
# Purpose: Inputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

variable "name" {
  description = "Prefix for resource names."
  type        = string
}

variable "domain_prefix" {
  description = "Prefix of the hosted sign-in domain. Must be unique across all AWS accounts in the region."
  type        = string
}

variable "callback_urls" {
  description = "URLs Cognito may redirect to after sign-in."
  type        = list(string)
}

variable "logout_urls" {
  description = "URLs Cognito may redirect to after sign-out."
  type        = list(string)
}

variable "deletion_protection" {
  description = "Protect the user pool (and its accounts) from deletion."
  type        = bool
  default     = true
}
