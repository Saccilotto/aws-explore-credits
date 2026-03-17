variable "project_name" {
  description = "Name prefix for resources."
  type        = string
}

variable "limit_amount" {
  description = "Monthly budget limit in USD."
  type        = string
  default     = "10"
}

variable "alert_email" {
  description = "Email address to receive budget alert notifications."
  type        = string
}
