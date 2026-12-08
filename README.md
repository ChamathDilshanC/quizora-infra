# Quizora AI — Infrastructure

| Field | Value |
|---|---|
| Repository | `quizora-infra` (Git submodule `infra/` of [`quizora-ai`](https://github.com/ChamathDilshanC/quizora-ai)) |
| Maintainer | [@ChamathDilshanC](https://github.com/ChamathDilshanC) |
| Created | 2026-12-09 |
| Last Modified | 2026-12-09 |
| Status | **Implemented, not applied** — validated and planned; no AWS resource has been created |

Terraform for the Quizora AI backend on AWS.

## Layout

```text
bootstrap/      once per account: state bucket and GitHub OIDC provider
envs/dev/       single server (low cost)
envs/prod/      Fargate + load balancer + RDS Multi-AZ
modules/        network, storage, queue, auth, ecr, app_iam, ec2_app, ecs_app, rds, github_deploy, monitoring
```

## Environments

| Component | `dev` | `prod` |
|---|---|---|
| Compute | One `t3.small` with Docker Compose | ECS Fargate: 2–4 API tasks, 1–3 worker tasks |
| Entry point | Caddy with a Let's Encrypt certificate | Application Load Balancer with your ACM certificate |
| Database | PostgreSQL + pgvector container on a separate volume, nightly dumps to S3 | RDS PostgreSQL 17, Multi-AZ, 7-day backups |
| Redis | Container on the server | Managed Redis you provide (for example Upstash) |
| Shared | S3, SQS + dead-letter queues, Cognito, ECR, Bedrock access, alarms, budget | same |

`dev` creates no load balancer, NAT gateway or RDS instance.

The Vercel frontend and the Redis provider account are not managed by Terraform.

### Cost

`dev` is **not free by itself**: the server, its two volumes and the public IPv4 address are billed hourly (roughly USD 20–25 a month in `ap-south-1` if left running; check current prices), plus Bedrock usage per request. AWS Free plan credits can cover this for a while. `prod` costs several times more. Destroy what you are not using.

## Prerequisites

- Terraform 1.11 or newer (CI uses 1.17.3)
- AWS account with root MFA, and credentials from AWS SSO or a profile (never in files in this repository)
- In the Bedrock console of your region: access to **Claude Haiku 5.5** and **Titan Text Embeddings V2** (Anthropic models ask for use-case details once per account)

## First deployment

Every `apply` creates billable resources. Review the plan first.

```bash
# 1. Once per account (local state; keep the file safe)
cd bootstrap
terraform init
terraform apply

# 2. The environment
cd ../envs/dev
cp backend.hcl.example backend.hcl                 # set the bucket printed by step 1
cp terraform.tfvars.example terraform.tfvars       # set origins, Cognito prefix, email
terraform init -backend-config=backend.hcl
terraform plan -out=dev.tfplan
terraform apply dev.tfplan
terraform output github_environment_variables
```

3. In the `quizora-backend` repository, create a GitHub environment named `dev` and add the printed values as **variables**. Add required reviewers for `prod`.
4. Run the **Deploy** workflow of `quizora-backend` and choose `dev`.
5. Open `<api_url>/actuator/health`.
6. Confirm the alert subscription email.

For `prod`, also create an ACM certificate for the API domain, pass the Redis URL as `TF_VAR_redis_url` (it is written to Parameter Store and never stored in state), and point your DNS name at `load_balancer_dns_name`.

## Checks

```bash
terraform fmt -check -recursive
terraform -chdir=envs/dev init -backend=false && terraform -chdir=envs/dev validate
tflint --init && tflint --recursive --config "$PWD/.tflint.hcl"
checkov -d . --config-file .checkov.yaml
```

CI runs these plus ShellCheck and a secret scan. CI does not run `plan` (no AWS credentials in this repository). Accepted Checkov findings and their reasons are listed in [.checkov.yaml](.checkov.yaml) and next to the affected resources.

## Operating the dev server

```bash
aws ssm start-session --target <instance-id>        # shell, no SSH
sudo tail -n 100 /var/log/cloud-init-output.log      # first-boot problems
sudo systemctl start quizora-backup                  # manual backup
```

Application logs are in CloudWatch under `/quizora/<env>/app`. Restore instructions: [modules/ec2_app](modules/ec2_app/README.md).

## Known limits

- The default `*.sslip.io` host name is a third-party DNS service and shares certificate rate limits; set `domain_name` for anything real.
- The single server is a single point of failure, and a deployment causes a short interruption.
- No WAF, load balancer access logs or VPC flow logs yet.

## Rules

`apply`, `destroy`, `import` and state changes need explicit authorization for each run. State files, `*.tfvars` and `backend.hcl` are never committed.

## Contributing

Follow [AGENTS.md](AGENTS.md) and the parent repository's [CONTRIBUTING.md](https://github.com/ChamathDilshanC/quizora-ai/blob/main/CONTRIBUTING.md).

## License

No license has been chosen yet.
