# Module: rds
# Purpose: PostgreSQL (with pgvector available) in private subnets; password kept in Parameter Store.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

resource "aws_db_subnet_group" "this" {
  name       = var.name
  subnet_ids = var.subnet_ids
}

resource "aws_security_group" "this" {
  name        = "${var.name}-db"
  description = "Database access from the application only"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "app" {
  security_group_id            = aws_security_group.this.id
  referenced_security_group_id = var.app_security_group_id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  description                  = "PostgreSQL from application tasks"
}

# Not Secrets Manager managed rotation on purpose: ECS reads secrets only when a task starts, so a scheduled
# rotation would cut running tasks off from the database. Rotate by raising password_version and redeploying.
ephemeral "random_password" "this" {
  length  = 40
  special = false
}

resource "aws_ssm_parameter" "password" {
  name             = var.password_parameter_name
  type             = "SecureString"
  value_wo         = ephemeral.random_password.this.result
  value_wo_version = var.password_version
}

resource "aws_db_instance" "this" {
  identifier     = var.name
  engine         = "postgres"
  engine_version = var.engine_version
  instance_class = var.instance_class

  db_name  = "quizora"
  username = "quizora"
  # Write-only: the password never appears in the state or the plan.
  password_wo         = ephemeral.random_password.this.result
  password_wo_version = var.password_version

  allocated_storage     = 20
  max_allocated_storage = 100
  storage_type          = "gp3"
  storage_encrypted     = true

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.this.id]
  publicly_accessible    = false
  multi_az               = var.multi_az

  # Server and upgrade logs only. Statement logging stays off because it would copy document text into the logs.
  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]

  backup_retention_period    = 7
  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true
  deletion_protection        = var.deletion_protection
  skip_final_snapshot        = false
  final_snapshot_identifier  = "${var.name}-final"
}
