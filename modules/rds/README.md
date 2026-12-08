# Module `rds`

PostgreSQL 17 in private subnets, encrypted, Multi-AZ by default, with the password in Parameter Store.

Inputs and outputs are documented in [variables.tf](variables.tf) and [outputs.tf](outputs.tf).

## Notes

- The application connects with the master user. A separate least-privilege database role is a follow-up.
- Rotate by raising `password_version`, applying, then redeploying.
