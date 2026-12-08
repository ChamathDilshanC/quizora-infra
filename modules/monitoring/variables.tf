# Module: monitoring
# Purpose: Inputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

variable "name" {
  description = "Prefix for resource names."
  type        = string
}

variable "alert_email" {
  description = "Receives alarms and budget warnings; confirm the subscription email. Empty disables both."
  type        = string
  default     = ""
}

variable "monthly_budget_usd" {
  description = "Monthly cost budget for the account."
  type        = number
  default     = 10
}

variable "dead_letter_queue_names" {
  description = "Dead-letter queues to watch."
  type        = list(string)
}

variable "instance_ids" {
  description = "Label to EC2 instance ID."
  type        = map(string)
  default     = {}
}

variable "load_balancer_arn_suffixes" {
  description = "Label to load balancer ARN suffix."
  type        = map(string)
  default     = {}
}
