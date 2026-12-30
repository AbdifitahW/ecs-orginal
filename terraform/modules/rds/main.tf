resource "aws_db_instance" "this" {
  instance_class = var.instance_class
  identifier     = "${var.name}-db"
  engine         = "postgres"
  engine_version = var.engine_version

  allocated_storage = var.allocated_storage
  storage_encrypted = true

  db_name             = "fider"
  username            = "fider"
  password_wo         = ephemeral.random_password.db.result
  password_wo_version = var.db_password_version

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.rds_sg_id]
  publicly_accessible    = false

  multi_az                = var.multi_az
  backup_retention_period = var.backup_retention_period
  deletion_protection     = var.deletion_protection
  skip_final_snapshot     = var.skip_final_snapshot

  tags = { Name = "${var.name}-db" }
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.name}-db-subnets"
  subnet_ids = var.private_subnet_ids
  tags       = { Name = "${var.name}-db-subnets" }
}

ephemeral "random_password" "db" {
  length           = 16
  special          = true
  override_special = "!$*()-_=+"
}

resource "aws_ssm_parameter" "database_url" {
  name             = "/${var.name}/rds/database_url"
  type             = "SecureString"
  value_wo         = "postgres://${aws_db_instance.this.username}:${ephemeral.random_password.db.result}@${aws_db_instance.this.address}:${aws_db_instance.this.port}/${aws_db_instance.this.db_name}?sslmode=require"
  value_wo_version = var.db_password_version
}
