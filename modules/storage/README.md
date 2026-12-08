# Module `storage`

One private, encrypted, versioned bucket: user uploads (`users/`), database dumps (`backups/`) and server operations files (`ops/`).

Inputs and outputs are documented in [variables.tf](variables.tf) and [outputs.tf](outputs.tf).

## Notes

- CORS allows only `PUT` from the listed frontend origins.
- Dumps expire after `backup_retention_days`; non-TLS access is denied.
