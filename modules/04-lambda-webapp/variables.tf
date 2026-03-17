variable "project_name" {
  description = "Name prefix for resources."
  type        = string
}

variable "runtime" {
  description = "Lambda runtime identifier."
  type        = string
  default     = "python3.12"
}
