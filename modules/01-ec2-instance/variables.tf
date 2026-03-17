variable "project_name" {
  description = "Name prefix for resources."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type. t2.micro is free-tier eligible."
  type        = string
  default     = "t2.micro"
}

variable "key_pair_name" {
  description = "Name of an existing EC2 key pair for SSH access. Leave empty to skip."
  type        = string
  default     = ""
}

variable "vpc_id" {
  description = "VPC ID to launch the instance in."
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID to launch the instance in."
  type        = string
}
