# Module: ec2_app
# Purpose: Outputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

output "instance_id" {
  description = "Server instance ID (the deploy workflow's EC2_INSTANCE_ID)."
  value       = aws_instance.this.id
}

output "instance_arn" {
  description = "Server instance ARN."
  value       = aws_instance.this.arn
}

output "public_ip" {
  description = "Elastic IP; point your domain here."
  value       = aws_eip.this.public_ip
}

output "api_url" {
  description = "Public base URL of the API."
  value       = "https://${local.site_address}"
}

output "deploy_document_name" {
  description = "SSM document that deploys an image (the deploy workflow's DEPLOY_DOCUMENT)."
  value       = aws_ssm_document.deploy.name
}

output "deploy_document_arn" {
  description = "ARN of the deploy document."
  value       = aws_ssm_document.deploy.arn
}

output "log_group_name" {
  description = "CloudWatch log group of the services."
  value       = aws_cloudwatch_log_group.this.name
}
