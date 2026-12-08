# Module: github_deploy
# Purpose: Outputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

output "role_arn" {
  description = "Role the deploy workflow assumes (AWS_DEPLOY_ROLE_ARN)."
  value       = aws_iam_role.this.arn
}
