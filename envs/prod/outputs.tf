# Environment: prod
# Purpose: Values needed by DNS, the deploy workflow and the frontend.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

output "load_balancer_dns_name" {
  description = "Create the API's DNS record pointing here."
  value       = module.services.load_balancer_dns_name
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
  description = "Set these in the backend repository's 'prod' GitHub environment."
  value = {
    AWS_REGION          = var.region
    AWS_DEPLOY_ROLE_ARN = module.github_deploy.role_arn
    ECR_REPOSITORY_URL  = module.ecr.repository_url
    DEPLOY_TARGET       = "ecs"
    ECS_CLUSTER         = module.services.cluster_name
    ECS_SERVICES        = join(" ", module.services.service_names)
    ECS_TASK_FAMILIES   = join(" ", module.services.task_families)
  }
}
