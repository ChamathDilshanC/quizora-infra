# Module: ecr
# Purpose: Inputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

variable "name" {
  description = "Prefix for resource names."
  type        = string
}

variable "kept_images" {
  description = "Number of images to keep for rollback."
  type        = number
  default     = 10
}

variable "force_delete" {
  description = "Allow deleting the repository while it still holds images."
  type        = bool
  default     = false
}
