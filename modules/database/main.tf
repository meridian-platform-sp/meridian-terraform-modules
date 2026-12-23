# --- Where it lives: private subnets only -------------------------------------
resource "aws_db_subnet_group" "this" {
  name       = "${var.name}-db"
  subnet_ids = var.private_subnet_ids
}

# --- Firewall: only the groups we name can connect ----------------------------
resource "aws_security_group" "db" {
  name        = "${var.name}-db"
  description = "Database: PostgreSQL from allowed groups only"
  vpc_id      = var.vpc_id

  tags = { Name = "${var.name}-db" }
}

# The database lets the app in...
resource "aws_vpc_security_group_ingress_rule" "db_in" {
  for_each = var.allowed_security_groups

  security_group_id            = aws_security_group.db.id
  description                  = "PostgreSQL from ${each.key}"
  referenced_security_group_id = each.value
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}

# ...and the app is allowed to call out to the database
resource "aws_vpc_security_group_egress_rule" "client_out" {
  for_each = var.allowed_security_groups

  security_group_id            = each.value
  description                  = "PostgreSQL to the database"
  referenced_security_group_id = aws_security_group.db.id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}

# --- The database -------------------------------------------------------------
resource "aws_db_instance" "this" {
  identifier     = "${var.name}-db"
  engine         = "postgres"
  engine_version = "17" # major version only, AWS handles the minor updates
  instance_class = var.instance_class
  multi_az       = var.multi_az

  allocated_storage = var.storage_gb
  storage_type      = "gp3"
  storage_encrypted = true

  db_name                     = "meridian"
  username                    = "meridian_admin"
  manage_master_user_password = true # AWS creates the password and keeps it in Secrets Manager

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false

  backup_retention_period   = var.protected ? 7 : 1
  deletion_protection       = var.protected
  skip_final_snapshot       = !var.protected
  final_snapshot_identifier = "${var.name}-db-final"
  copy_tags_to_snapshot     = true
}
