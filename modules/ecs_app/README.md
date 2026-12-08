# Module `ecs_app`

Fargate `api` and `worker` services behind an HTTPS Application Load Balancer, with autoscaling.

Inputs and outputs are documented in [variables.tf](variables.tf) and [outputs.tf](outputs.tf).

## Notes

- The first apply references an image tag that does not exist yet; tasks start after the first deployment.
- Terraform ignores later task definition revisions; the deploy workflow starts from the latest revision, so configuration changes take effect at the next deployment.
