# Module: ecs_app
# Purpose: Outputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

output "task_security_group_id" {
  description = "Security group of the tasks; allow it on the database."
  value       = aws_security_group.tasks.id
}

output "load_balancer_dns_name" {
  description = "Point the API's DNS name here."
  value       = aws_lb.this.dns_name
}

output "load_balancer_arn_suffix" {
  description = "Load balancer identifier used in CloudWatch metrics."
  value       = aws_lb.this.arn_suffix
}

output "cluster_name" {
  description = "ECS cluster (the deploy workflow's ECS_CLUSTER)."
  value       = aws_ecs_cluster.this.name
}

output "service_names" {
  description = "Service names, API first."
  value       = [aws_ecs_service.this["api"].name, aws_ecs_service.this["worker"].name]
}

output "task_families" {
  description = "Task definition families in the same order as service_names."
  value       = [aws_ecs_task_definition.this["api"].family, aws_ecs_task_definition.this["worker"].family]
}

output "service_arns" {
  description = "Service ARNs the deploy role may update."
  value       = [for s in aws_ecs_service.this : s.id]
}

output "role_arns" {
  description = "Roles the deploy role must be able to pass to ECS."
  value       = [aws_iam_role.execution.arn, aws_iam_role.task.arn]
}
