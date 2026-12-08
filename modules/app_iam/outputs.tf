# Module: app_iam
# Purpose: Outputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

output "policy_arn" {
  description = "ARN of the runtime policy; attach it to the instance or task role."
  value       = aws_iam_policy.this.arn
}

output "llm_inference_profile_id" {
  description = "Inference profile the backend must call; its LLM_MODEL."
  value       = "global.${var.llm_model_id}"
}

output "embedding_model_id" {
  description = "Embedding model the backend must call; its EMBEDDING_MODEL."
  value       = var.embedding_model_id
}
