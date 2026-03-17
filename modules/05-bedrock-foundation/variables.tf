variable "project_name" {
  description = "Name prefix for resources."
  type        = string
}

variable "model_id" {
  description = <<-EOT
    Bedrock foundation model ID to invoke.

    Amazon models (NO agreement needed -- zero friction):
      - amazon.titan-text-lite-v1       (cheapest, good default)
      - amazon.titan-text-express-v1    (more capable)
      - amazon.nova-micro-v1:0          (newest, very cheap)
      - amazon.nova-lite-v1:0           (multimodal capable)

    Third-party models (require enable_model_agreement = true):
      - meta.llama3-8b-instruct-v1:0    (Marketplace agreement)
      - anthropic.claude-3-haiku-20240307 (agreement + use case form)
  EOT
  type        = string
  default     = "amazon.titan-text-lite-v1"
}

variable "enable_model_agreement" {
  description = <<-EOT
    Automate Marketplace agreement creation for third-party models.

    Set to true when using non-Amazon models (Meta, Anthropic, Cohere, etc.).
    Has no effect for Amazon models (Titan, Nova) which need no agreement.

    For Anthropic models, you must ALSO submit a one-time use case form
    via the Bedrock console or PutUseCaseForModelAccess API before this
    will work.
  EOT
  type        = bool
  default     = false
}
