# ===========================================================================
# AWS Explore Credits -- Root Module
#
# This file orchestrates all 5 activity modules. Each module can be toggled
# independently via the enable_* variables.
# ===========================================================================

# ---------------------------------------------------------------------------
# Shared networking: default VPC + default subnets
# Defined once here so EC2 and RDS modules don't race to create them.
# aws_default_vpc adopts an existing default VPC or creates one if missing.
# ---------------------------------------------------------------------------
resource "aws_default_vpc" "default" {
  tags = { Name = "default" }
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [aws_default_vpc.default.id]
  }
  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}

# ---------------------------------------------------------------------------
# 1. EC2 Instance
# Satisfies: "Launch an instance using EC2"
# ---------------------------------------------------------------------------
module "ec2_instance" {
  source = "./modules/01-ec2-instance"
  count  = var.enable_ec2 ? 1 : 0

  project_name  = var.project_name
  instance_type = var.ec2_instance_type
  key_pair_name = var.ec2_key_pair_name
  vpc_id        = aws_default_vpc.default.id
  subnet_id     = data.aws_subnets.default.ids[0]
}

# ---------------------------------------------------------------------------
# 2. AWS Budgets
# Satisfies: "Set up a cost budget using AWS Budgets"
# ---------------------------------------------------------------------------
module "aws_budgets" {
  source = "./modules/02-aws-budgets"
  count  = var.enable_budgets ? 1 : 0

  project_name = var.project_name
  limit_amount = var.budget_limit_amount
  alert_email  = var.budget_alert_email
}

# ---------------------------------------------------------------------------
# 3. RDS Database
# Satisfies: "Create an Aurora or RDS database"
# ---------------------------------------------------------------------------
module "rds_database" {
  source = "./modules/03-rds-database"
  count  = var.enable_rds ? 1 : 0

  project_name    = var.project_name
  engine          = var.rds_engine
  instance_class  = var.rds_instance_class
  master_username = var.rds_master_username
  master_password = var.rds_master_password
  vpc_id          = aws_default_vpc.default.id
  vpc_cidr        = aws_default_vpc.default.cidr_block
  subnet_ids      = data.aws_subnets.default.ids
}

# ---------------------------------------------------------------------------
# 4. Lambda Web App
# Satisfies: "Create a web app using AWS Lambda"
# ---------------------------------------------------------------------------
module "lambda_webapp" {
  source = "./modules/04-lambda-webapp"
  count  = var.enable_lambda ? 1 : 0

  project_name = var.project_name
  runtime      = var.lambda_runtime
}

# ---------------------------------------------------------------------------
# 5. Bedrock Foundation Model
# Satisfies: "Use a foundation model in the Amazon Bedrock"
# ---------------------------------------------------------------------------
module "bedrock_foundation" {
  source = "./modules/05-bedrock-foundation"
  count  = var.enable_bedrock ? 1 : 0

  project_name           = var.project_name
  model_id               = var.bedrock_model_id
  enable_model_agreement = var.bedrock_enable_model_agreement
}
