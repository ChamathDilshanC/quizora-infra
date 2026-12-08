# Module: rds
# Purpose: Outputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

output "jdbc_url" {
  description = "JDBC URL requiring TLS."
  value       = "jdbc:postgresql://${aws_db_instance.this.endpoint}/${aws_db_instance.this.db_name}?sslmode=require"
}

output "username" {
  description = "Database user."
  value       = aws_db_instance.this.username
}

output "password_parameter_arn" {
  description = "SecureString parameter holding the password."
  value       = aws_ssm_parameter.password.arn
}
