# ==========================================
# AWS Secrets Manager
# ==========================================

resource "aws_secretsmanager_secret" "database" {
  name        = "${var.environment}/javaapp/database"
  description = "Database credentials for Java application"

  recovery_window_in_days = 0

  tags = {
    Name        = "${var.environment}-javaapp-db-secret"
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "database" {
  secret_id = aws_secretsmanager_secret.database.id

  secret_string = jsonencode({
    DB_HOST     = module.rds.rds_instance_address
    DB_USERNAME = var.db_username
    DB_PASSWORD = var.db_password
  })
}
