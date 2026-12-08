# Module `github_deploy`

IAM role assumed by the backend repository's deploy workflow through GitHub OIDC.

Inputs and outputs are documented in [variables.tf](variables.tf) and [outputs.tf](outputs.tf).

## Notes

- The trust policy names one repository (immutable subject) and one GitHub environment.
- Requires the OIDC provider from the `bootstrap` stack.
