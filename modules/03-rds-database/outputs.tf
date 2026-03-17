output "endpoint" {
  description = "Connection endpoint for the RDS instance."
  value       = aws_db_instance.this.endpoint
}

output "db_name" {
  description = "Name of the created database."
  value       = aws_db_instance.this.db_name
}
