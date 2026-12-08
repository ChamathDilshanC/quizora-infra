# Module: storage
# Purpose: Inputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

variable "name" {
  description = "Prefix for resource names."
  type        = string
}

variable "cors_origins" {
  description = "Frontend origins allowed to upload from the browser, e.g. https://app.example.com."
  type        = list(string)

  validation {
    condition     = !contains(var.cors_origins, "*")
    error_message = "List explicit origins; a wildcard is not allowed."
  }
}

variable "backup_retention_days" {
  description = "Days to keep database dumps under backups/."
  type        = number
  default     = 14
}

variable "force_destroy" {
  description = "Allow destroying the bucket while it still holds objects. Keep false outside throwaway environments."
  type        = bool
  default     = false
}
