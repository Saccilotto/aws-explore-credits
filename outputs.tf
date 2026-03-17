# ===========================================================================
# Root Outputs -- aggregated from all activity modules
# ===========================================================================

# ---------------------------------------------------------------------------
# EC2
# ---------------------------------------------------------------------------
output "ec2_instance_id" {
  description = "EC2 instance ID."
  value       = var.enable_ec2 ? module.ec2_instance[0].instance_id : null
}

output "ec2_public_ip" {
  description = "Public IP of the EC2 instance."
  value       = var.enable_ec2 ? module.ec2_instance[0].public_ip : null
}

# ---------------------------------------------------------------------------
# AWS Budgets
# ---------------------------------------------------------------------------
output "budget_name" {
  description = "Name of the created AWS budget."
  value       = var.enable_budgets ? module.aws_budgets[0].budget_name : null
}

# ---------------------------------------------------------------------------
# RDS
# ---------------------------------------------------------------------------
output "rds_endpoint" {
  description = "RDS instance connection endpoint."
  value       = var.enable_rds ? module.rds_database[0].endpoint : null
}

# ---------------------------------------------------------------------------
# Lambda
# ---------------------------------------------------------------------------
output "lambda_function_name" {
  description = "Lambda function name."
  value       = var.enable_lambda ? module.lambda_webapp[0].function_name : null
}

output "lambda_function_url" {
  description = "Public HTTPS URL for the Lambda function."
  value       = var.enable_lambda ? module.lambda_webapp[0].function_url : null
}

# ---------------------------------------------------------------------------
# Bedrock
# ---------------------------------------------------------------------------
output "bedrock_model_id" {
  description = "Bedrock model ID that was invoked."
  value       = var.enable_bedrock ? module.bedrock_foundation[0].model_id : null
}

output "bedrock_invocation_status" {
  description = "Status of the Bedrock model invocation."
  value       = var.enable_bedrock ? module.bedrock_foundation[0].invocation_status : null
}
