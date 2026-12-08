# Module `ec2_app`

One server running the backend, PostgreSQL + pgvector, Redis and Caddy with Docker Compose.

Inputs and outputs are documented in [variables.tf](variables.tf) and [outputs.tf](outputs.tf).

## Notes

- No SSH. Use `aws ssm start-session --target <instance-id>`.
- The database lives on a separate EBS volume that is snapshotted if destroyed; nightly dumps also go to S3.
- `files/` is synced from S3 on every deployment. Changes to the first-boot template do not touch a running server.
- The instance metadata hop limit is 2 so containers can use the instance role; every container on the server can therefore use it.
- Restore: `aws s3 cp s3://<bucket>/backups/<env>/<file>.dump - | docker compose --env-file app.env exec -T postgres pg_restore -U quizora -d quizora --clean --if-exists` from `/opt/quizora`.
