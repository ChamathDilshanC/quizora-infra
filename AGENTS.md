# AGENTS.md — quizora-infra

| Field | Value |
|---|---|
| Scope | This repository (`quizora-infra`, submodule `infra/` of `quizora-ai`) |
| Governance | Project Engineering Governance V3.2 |
| Canonical policy | [quizora-ai/AGENTS.md](https://github.com/ChamathDilshanC/quizora-ai/blob/main/AGENTS.md) |
| Maintainer | ChamathDilshanC |
| Created | 2026-12-09 |
| Last Modified | 2026-12-09 |

This file adds infrastructure-specific rules to the canonical project policy in the parent repository. The parent `AGENTS.md` is the source of truth for the full engineering lifecycle. If you work in this repository on its own, read the parent `AGENTS.md` from the link above before you start.

## 1. Repository purpose

Terraform modules and environments for the Quizora AI backend on AWS. Status: **implemented, not applied**. Vercel and the Redis provider are not managed here.

## 2. Required reading sequence

1. This `AGENTS.md` and [CLAUDE.md](CLAUDE.md).
2. Parent [AGENTS.md](https://github.com/ChamathDilshanC/quizora-ai/blob/main/AGENTS.md) (canonical rules).
3. [README.md](README.md).
4. Parent docs: [ARCHITECTURE](https://github.com/ChamathDilshanC/quizora-ai/blob/main/docs/ARCHITECTURE.md) (Deployment Topology, Secrets Boundaries), [QUALITY_GATES](https://github.com/ChamathDilshanC/quizora-ai/blob/main/docs/QUALITY_GATES.md), [ADRs](https://github.com/ChamathDilshanC/quizora-ai/tree/main/docs/ADR).

## 3. Infrastructure rules (non-negotiable)

- **No unauthorized changes to real infrastructure.** `terraform apply`, `terraform destroy`, `terraform import`, and `terraform state` mutations require explicit user authorization for that specific run. `plan` is allowed.
- **No secrets in Git.** Never commit `*.tfstate`, `*.tfstate.backup`, `.terraform/`, real `*.tfvars`, access keys, or provider tokens. Use environment variables, AWS SSO/profiles, or GitHub OIDC.
- **Least privilege.** Each service gets its own IAM role with only the actions and resources it needs. No wildcard `*` actions on `*` resources.
- **Private by default.** S3 buckets block public access and use encryption; databases are not publicly reachable in `prod`.
- **Free-tier guard.** `envs/dev` must not create ALB, NAT Gateway, or RDS.
- **Remote state** in an encrypted, versioned S3 bucket with locking; never use local state for shared environments.
- Do not change account-level security settings, deployment credentials, or repository protection rules without explicit authorization.

## 4. Terraform conventions

- Reusable logic in `modules/`; environments in `envs/<env>/` compose modules only.
- Each module has `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, and a short `README.md`.
- Pin `required_version` and provider versions; commit `.terraform.lock.hcl`.
- `snake_case` for resources, variables, and outputs; every variable and output has a `description`.
- Tag every resource with at least `project = "quizora"`, `environment`, and `managed_by = "terraform"`.
- File headers: each new `.tf` file starts with a `#` comment block giving purpose, `Author: ChamathDilshanC`, `Created: YYYY-MM-DD`, `Last Modified: YYYY-MM-DD`.

## 5. Git workflow (summary of the canonical policy)

- Never commit or push directly to `main`. One dedicated branch per task (`feat/`, `fix/`, `docs/`, `refactor/`, `security/`, `ci/`, `chore/`, `build/`, `perf/`, `test/`, `hotfix/` + kebab-case name).
- Conventional Commits; stage explicit paths only.
- Author identity: `ChamathDilshanC` with the owner-verified email only. No assistant, model, or tool attribution and no `Co-authored-by` trailers.
- Push, open a PR to `main` with the mandatory sections (include the `terraform plan` summary for infra changes), merge with a merge commit when checks pass, **never delete the local or remote branch**.
- Forbidden: force push, history rewrite, `git reset --hard`, `git clean -fd`, `git branch -D`, deleting remote branches, bypassing checks.
- After merging, update the submodule pointer in `quizora-ai` through its own branch and PR when the parent should track the new commit.

## 6. Quality gates

Run `terraform fmt -check -recursive`, `terraform validate` for each stack, TFLint, Checkov (`.checkov.yaml`) and ShellCheck, and `terraform plan` for each changed environment when AWS access is available. New Checkov exceptions need a written reason. Report actual results: Passed, Failed, Not applicable, Not run, or Blocked. Never invent results. A merged PR is not a successful deployment.

## 7. Brand Book

Not applicable to this repository.

## 8. Definition of Done

Follow the Definition of Done and final report format in the parent `AGENTS.md`.
