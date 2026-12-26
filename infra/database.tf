# Generate database password
resource "random_password" "db" {
  length  = 24
  special = false
}

# Store password in Secrets Manager
resource "aws_secretsmanager_secret" "db" {
  name                    = "${local.resource_prefix}-db-password"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id     = aws_secretsmanager_secret.db.id
  secret_string = random_password.db.result
}

# RDS subnet group
resource "aws_db_subnet_group" "main" {
  name       = "${local.resource_prefix}-db-subnets"
  subnet_ids = aws_subnet.private[*].id
}

# PostgreSQL database
resource "aws_db_instance" "main" {
  identifier        = "${local.resource_prefix}-postgres"
  engine            = "postgres"
  engine_version    = "16"
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  storage_type      = "gp3"

  db_name  = "votes"
  username = "voteadmin"
  password = random_password.db.result

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  publicly_accessible = false
  skip_final_snapshot = true
  deletion_protection = false

  backup_retention_period = 0

  tags = {
    Name = "${local.resource_prefix}-postgres"
  }
}
