resource "aws_db_subnet_group" "ecommerce_rds" {
  name       = "${var.project_name}-rds-subnet-group"
  subnet_ids = aws_subnet.private[*].id

  tags = {
    Name = "${var.project_name}-rds-subnet-group"
  }
}

# 1. PostgreSQL RDS Instance — Backing Users Microservice (eCommerceUsers)
resource "aws_db_instance" "users_postgres" {
  identifier              = "${var.project_name}-users-postgres"
  engine                  = "postgres"
  engine_version          = "16.4"
  instance_class          = var.rds_instance_class
  allocated_storage       = 20
  max_allocated_storage   = 50
  storage_encrypted       = true
  db_name                 = "eCommerceUsers"
  username                = var.postgres_master_username
  password                = var.postgres_master_password
  db_subnet_group_name    = aws_db_subnet_group.ecommerce_rds.name
  vpc_security_group_ids  = [aws_security_group.rds_sg.id]
  publicly_accessible     = false
  backup_retention_period = 7
  skip_final_snapshot     = true

  tags = {
    Name    = "${var.project_name}-users-postgres"
    Service = "users-api"
  }
}

# 2. MySQL RDS Instance — Backing Products Microservice (eCommerceProducts)
resource "aws_db_instance" "products_mysql" {
  identifier              = "${var.project_name}-products-mysql"
  engine                  = "mysql"
  engine_version          = "8.4.3"
  instance_class          = var.rds_instance_class
  allocated_storage       = 20
  max_allocated_storage   = 50
  storage_encrypted       = true
  db_name                 = "eCommerceProducts"
  username                = var.mysql_master_username
  password                = var.mysql_master_password
  db_subnet_group_name    = aws_db_subnet_group.ecommerce_rds.name
  vpc_security_group_ids  = [aws_security_group.rds_sg.id]
  publicly_accessible     = false
  backup_retention_period = 7
  skip_final_snapshot     = true

  tags = {
    Name    = "${var.project_name}-products-mysql"
    Service = "products-api"
  }
}
