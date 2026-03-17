# ---------------------------------------------------------------------------
# Shared Variables
# ---------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region for all resources. Use a region with Bedrock support."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name prefix applied to all resources for easy identification."
  type        = string
  default     = "explore-aws"
}

# ---------------------------------------------------------------------------
# Module Toggles
# Set any of these to false to skip a specific activity.
# ---------------------------------------------------------------------------

variable "enable_ec2" {
  description = "Enable the EC2 instance activity."
  type        = bool
  default     = true
}

variable "enable_budgets" {
  description = "Enable the AWS Budgets activity."
  type        = bool
  default     = true
}

variable "enable_rds" {
  description = "Enable the RDS database activity."
  type        = bool
  default     = true
}

variable "enable_lambda" {
  description = "Enable the Lambda web app activity."
  type        = bool
  default     = true
}

variable "enable_bedrock" {
  description = "Enable the Bedrock foundation model activity."
  type        = bool
  default     = true
}

# ---------------------------------------------------------------------------
# EC2 Configuration
# ---------------------------------------------------------------------------

variable "ec2_instance_type" {
  description = "EC2 instance type. t2.micro is free-tier eligible."
  type        = string
  default     = "t2.micro"
}

variable "ec2_key_pair_name" {
  description = "Name of an existing EC2 key pair for SSH access. Leave empty to skip SSH."
  type        = string
  default     = ""
}

# ---------------------------------------------------------------------------
# AWS Budgets Configuration
# ---------------------------------------------------------------------------

variable "budget_limit_amount" {
  description = "Monthly budget limit in USD."
  type        = string
  default     = "10"
}

variable "budget_alert_email" {
  description = "Email address to receive budget alerts."
  type        = string
}

# ---------------------------------------------------------------------------
# RDS Configuration
# ---------------------------------------------------------------------------

variable "rds_engine" {
  description = "Database engine: mysql, postgres, or aurora-mysql."
  type        = string
  default     = "mysql"

  validation {
    condition     = contains(["mysql", "postgres", "aurora-mysql"], var.rds_engine)
    error_message = "Allowed values: mysql, postgres, aurora-mysql."
  }
}

variable "rds_instance_class" {
  description = "RDS instance class. db.t3.micro is free-tier eligible."
  type        = string
  default     = "db.t3.micro"
}

variable "rds_master_username" {
  description = "Master username for the RDS instance."
  type        = string
  default     = "admin"
}

variable "rds_master_password" {
  description = "Master password for the RDS instance. Use a strong password."
  type        = string
  sensitive   = true
}

# ---------------------------------------------------------------------------
# Lambda Configuration
# ---------------------------------------------------------------------------

variable "lambda_runtime" {
  description = "Lambda runtime. python3.12 is a solid default."
  type        = string
  default     = "python3.12"
}

# ---------------------------------------------------------------------------
# Bedrock Configuration
# ---------------------------------------------------------------------------

variable "bedrock_model_id" {
  description = "Bedrock foundation model ID to invoke."
  type        = string
  default     = "amazon.titan-text-lite-v1"
}

variable "bedrock_enable_model_agreement" {
  description = "Automate Marketplace agreement for third-party Bedrock models. Not needed for Amazon Titan/Nova."
  type        = bool
  default     = false
}
