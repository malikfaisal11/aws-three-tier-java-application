
# ==========================================
# RDS Module - MySQL Database
# ==========================================

# DB Subnet Group
resource "aws_db_subnet_group" "main" {
  name       = "${var.environment}-db-subnet-group"
  subnet_ids = var.subnet_ids

  tags = {
    Name        = "${var.environment}-db-subnet-group"
    Environment = var.environment
  }
}

# ==========================================
# MySQL RDS Instance
# ==========================================

resource "aws_db_instance" "main" {
  identifier = "${var.environment}-database"

  # Database Engine
  engine         = "mysql"
  engine_version = "8.0"
  instance_class = "db.t3.micro"

  # Storage Configuration
  allocated_storage     = 20
  max_allocated_storage = 50
  storage_type          = "gp2"
  storage_encrypted     = true

  # Database Credentials
  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  # Network Configuration
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = var.security_group_ids

  publicly_accessible = false

  # Availability Configuration
  multi_az = false

  # Backup Configuration
  backup_retention_period = 1
  backup_window           = "03:00-04:00"
  maintenance_window      = "sun:04:00-sun:05:00"

  # Deletion Configuration
  skip_final_snapshot = true
  deletion_protection = false

  tags = {
    Name        = "${var.environment}-database"
    Environment = var.environment
  }
}
