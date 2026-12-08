# Module: queue
# Purpose: Outputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

output "ingest_queue_url" {
  description = "URL of the ingest queue."
  value       = aws_sqs_queue.this["ingest-jobs"].url
}

output "generate_queue_url" {
  description = "URL of the generation queue."
  value       = aws_sqs_queue.this["generate-jobs"].url
}

output "queue_arns" {
  description = "ARNs of the two job queues."
  value       = [for q in aws_sqs_queue.this : q.arn]
}

output "queue_names" {
  description = "Names of the two job queues."
  value       = [for q in aws_sqs_queue.this : q.name]
}

output "dead_letter_queue_names" {
  description = "Names of the dead-letter queues."
  value       = [for q in aws_sqs_queue.dead_letter : q.name]
}
