# Module: queue
# Purpose: Inputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

variable "name" {
  description = "Prefix for resource names."
  type        = string
}

variable "max_receive_count" {
  description = "Receives before a message moves to the dead-letter queue. Must equal the backend's max attempts."
  type        = number
  default     = 3
}
