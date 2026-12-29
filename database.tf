resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-db-subnets"
  subnet_ids = aws_subnet.private[*].id
}

# Password is generated and managed by RDS in Secrets Manager —
# no plaintext secret ever lands in code, state variables, or git.
resource "aws_db_instance" "main" {
  identifier                  = "${var.project_name}-db"
  engine                      = "mysql"
  engine_version              = "8.0"
  instance_class              = var.db_instance_class
  allocated_storage           = 20
  storage_type                = "gp3"
  storage_encrypted           = true
  db_name                     = var.db_name
  username                    = var.db_username
  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false
  multi_az               = true
  backup_retention_period = 7
  deletion_protection    = false # set true for production
  skip_final_snapshot    = true  # set false for production

  tags = { Name = "${var.project_name}-db" }
}
