# Quizora AI — Infrastructure

| Field | Value |
|---|---|
| Repository | `quizora-infra` (Git submodule `infra/` of [`quizora-ai`](https://github.com/ChamathDilshanC/quizora-ai)) |
| Maintainer | [@ChamathDilshanC](https://github.com/ChamathDilshanC) |
| Created | 2026-12-09 |
| Last Modified | 2026-12-09 |
| Status | **Not scaffolded** — documentation and governance only |

Terraform infrastructure as code for **Quizora AI**: AWS (networking, compute, S3, SQS, IAM, ECR, database), Vercel, and Upstash Redis.

## Implemented resources

None yet. No Terraform code exists in this repository.

## Planned layout (Proposed)

```text
quizora-infra/
├── modules/
│   ├── vpc/
│   ├── ec2/      # Free-tier single instance (Docker Compose)
│   ├── ecs/      # Production: Fargate api + worker services
│   ├── rds/      # Production: PostgreSQL + pgvector
│   ├── s3/       # Private upload bucket
│   ├── sqs/      # ingest-jobs, generate-jobs + dead-letter queues
│   ├── iam/      # Least-privilege roles
│   └── ecr/      # Backend image registry
└── envs/
    ├── dev/      # Free-tier setup
    └── prod/     # Production setup
```

## Environments (Proposed)

| Component | `dev` (free tier, MVP) | `prod` |
|---|---|---|
| Backend | One EC2 instance, Docker Compose, Elastic IP, Caddy/Nginx + Let's Encrypt | ECS Fargate + ALB + ACM |
| Database | Postgres + pgvector container on EC2, or Neon / Supabase free tier | RDS PostgreSQL + pgvector, Multi-AZ |
| Storage | S3 (private, Block Public Access) | S3 |
| Jobs | SQS (or Redis queue) | SQS + dead-letter queues |
| Redis | Upstash free plan | Upstash pay-as-you-go |
| Frontend | Vercel Hobby | Vercel Pro |

**Free-tier rule:** do not create ALB, NAT Gateway, or RDS in `dev`; they consume AWS Free plan credits fastest.

Full design: [Architecture — Deployment Topology](https://github.com/ChamathDilshanC/quizora-ai/blob/main/docs/ARCHITECTURE.md)

## State management (Proposed)

- Remote backend: versioned, encrypted S3 bucket with state locking.
- The state bucket is created once, outside these environments (bootstrap step to be documented).
- Never commit `*.tfstate`, `*.tfvars` with real values, or provider credentials.

## Prerequisites

- Terraform CLI (version to be pinned in `required_version` when code is added)
- AWS account with root-user MFA and an IAM role/user for Terraform
- Vercel and Upstash API tokens, provided through environment variables

## Commands

No Terraform configuration exists yet. Once an environment is added, the standard workflow from `envs/<env>/` will be:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply     # only with explicit authorization
terraform destroy   # only with explicit authorization
```

`terraform apply` and `terraform destroy` change real cloud resources and costs. Run them only when explicitly authorized.

## Cost controls (Proposed)

- AWS Budgets alert at USD 1–5.
- Destroy test environments when finished.
- The AWS Free plan (up to USD 200 credits, up to 6 months) closes the account when it ends; decide on upgrade or migration before then.

## Contributing

Follow [AGENTS.md](AGENTS.md) and the parent repository's [CONTRIBUTING.md](https://github.com/ChamathDilshanC/quizora-ai/blob/main/CONTRIBUTING.md).

## License

No license has been chosen yet.
