output "invocation_status" {
  description = "Status of the Bedrock model invocation."
  value       = "completed (see ${local.output_file} for full response)"
}

output "model_id" {
  description = "The Bedrock model ID that was invoked."
  value       = var.model_id
}

output "model_arn" {
  description = "Full ARN of the invoked model."
  value       = local.model_arn
}

output "is_amazon_model" {
  description = "Whether the model is Amazon-owned (no agreement needed)."
  value       = local.is_amazon_model
}
