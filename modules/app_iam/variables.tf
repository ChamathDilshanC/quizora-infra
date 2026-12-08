# Module: app_iam
# Purpose: Inputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

variable "name" {
  description = "Prefix for resource names."
  type        = string
}

variable "bucket_arn" {
  description = "ARN of the data bucket."
  type        = string
}

variable "queue_arns" {
  description = "ARNs of the job queues."
  type        = list(string)
}

variable "llm_model_id" {
  description = "Foundation model ID of the question generator, without the 'global.' prefix."
  type        = string
  default     = "anthropic.claude-haiku-5-5"
}

variable "embedding_model_id" {
  description = "Foundation model ID of the embedding model."
  type        = string
  default     = "amazon.titan-embed-text-v2:0"
}
