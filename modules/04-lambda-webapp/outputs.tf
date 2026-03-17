output "function_name" {
  description = "Name of the Lambda function."
  value       = aws_lambda_function.webapp.function_name
}

output "function_url" {
  description = "Public HTTPS URL for the Lambda function."
  value       = aws_lambda_function_url.webapp.function_url
}
