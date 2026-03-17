variable "project_name" {
  description = "Name prefix for resources."
  type        = string
}

variable "engine" {
  description = "Database engine: mysql or postgres."
  type        = string
  default     = "mysql"

  validation {
    condition     = contains(["mysql", "postgres"], var.engine)
    error_message = "Allowed values: mysql, postgres."
  }
}

variable "instance_class" {
  description = "RDS instance class. db.t3.micro is free-tier eligible."
  type        = string
  default     = "db.t3.micro"
}

variable "master_username" {
  description = "Master username for the RDS instance."
  type        = string
  default     = "admin"
}

variable "master_password" {
  description = "Master password for the RDS instance."
  type        = string
  sensitive   = true
}

variable "vpc_id" {
  description = "VPC ID to create RDS resources in."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC, used to restrict inbound DB access."
  type        = string
  default     = "172.31.0.0/16"
}

variable "subnet_ids" {
  description = "List of subnet IDs for the DB subnet group (minimum 2 AZs)."
  type        = list(string)
}
