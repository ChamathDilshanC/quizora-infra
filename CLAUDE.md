# Claude Code Project Instructions — quizora-infra

@AGENTS.md

## Operating rules

- Read and follow this repository's AGENTS.md and the canonical parent policy it links to (quizora-ai/AGENTS.md) before making changes.
- When this repository is checked out as the `infra/` submodule of quizora-ai, the parent's `../AGENTS.md` and `../CLAUDE.md` also apply; open them directly if they were not loaded.
- Never run `terraform apply`, `terraform destroy`, `terraform import`, or state-mutating commands without explicit user authorization for that run.
- Follow the source header and author/date standards for all applicable changed files.
- Follow the mandatory branching, validation, documentation, commit, pull request, safe merge and branch preservation policies.
- If imported instructions are unavailable, open AGENTS.md directly.
- If instructions conflict, investigate and report the conflict before proceeding with an affected operation.

## Project commands

```bash
terraform fmt -check -recursive
terraform -chdir=envs/dev init -backend=false && terraform -chdir=envs/dev validate
tflint --init && tflint --recursive --config "$PWD/.tflint.hcl"
checkov -d . --config-file .checkov.yaml
```

See README.md. Never run `apply` or `destroy` without authorization for that run.
