# Environment: dev
# Purpose: Values needed by the deploy workflow and the frontend.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

output "api_url" {
  description = "Base URL of the API."
  value       = module.server.api_url
}

output "public_ip" {
  description = "Elastic IP of the server."
  value       = module.server.public_ip
}

output "auth" {
  description = "Sign-in settings for the frontend."
  value = {
    issuer_uri    = module.auth.issuer_uri
    client_id     = module.auth.client_id
    hosted_domain = module.auth.hosted_domain
  }
}

output "github_environment_variables" {
  description = "Set these in the backend repository's 'dev' GitHub environment."
  value = {
    AWS_REGION          = var.region
    AWS_DEPLOY_ROLE_ARN = module.github_deploy.role_arn
    ECR_REPOSITORY_URL  = module.ecr.repository_url
    DEPLOY_TARGET       = "ec2"
    EC2_INSTANCE_ID     = module.server.instance_id
    DEPLOY_DOCUMENT     = module.server.deploy_document_name
  }
}
