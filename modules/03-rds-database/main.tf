# ===========================================================================
# Module: 03-rds-database
# Activity: "Create an Aurora or RDS database"
#
# Triggers the CreateDBInstance API call, which satisfies the Explore AWS
# credit activity. VPC and subnets are managed at the root module level.
# ===========================================================================

locals {
  engine_version = {
    mysql    = "8.0"
    postgres = "15"
  }
  port = {
    mysql    = 3306
    postgres = 5432
  }
}

# ---------------------------------------------------------------------------
# DB Subnet Group (required even when using the default VPC)
# ---------------------------------------------------------------------------
resource "aws_db_subnet_group" "this" {
  name       = "${var.project_name}-rds-subnet-group"
  subnet_ids = var.subnet_ids

  tags = {
    Name = "${var.project_name}-rds-subnet-group"
  }
}

# ---------------------------------------------------------------------------
# Security Group: allow inbound on the DB port from within the VPC only
# ---------------------------------------------------------------------------
resource "aws_security_group" "rds" {
  name        = "${var.project_name}-rds-sg"
  description = "Security group for ${var.project_name} RDS instance"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = local.port[var.engine]
    to_port     = local.port[var.engine]
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
    description = "Allow DB access from within VPC"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name = "${var.project_name}-rds-sg"
  }
}

# ---------------------------------------------------------------------------
# RDS Instance
# ---------------------------------------------------------------------------
resource "aws_db_instance" "this" {
  identifier        = "${var.project_name}-rds"
  engine            = var.engine
  engine_version    = local.engine_version[var.engine]
  instance_class    = var.instance_class
  allocated_storage = 20
  storage_type      = "gp3"

  db_name  = "exploreaws"
  username = var.master_username
  password = var.master_password

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  # Free-tier and cost-minimizing settings
  publicly_accessible     = false
  skip_final_snapshot     = true
  backup_retention_period = 0
  deletion_protection     = false

  tags = {
    Name = "${var.project_name}-rds"
  }
}
