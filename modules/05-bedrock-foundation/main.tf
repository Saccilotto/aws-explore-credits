# ===========================================================================
# Module: 05-bedrock-foundation
# Activity: "Use a foundation model in the Amazon Bedrock"
#
# MODEL ACCESS (post-September 2025 simplification):
#   - Amazon models (Titan, Nova): NO agreement needed. Just invoke with
#     proper IAM permissions. This is the zero-friction default path.
#   - Third-party models (Anthropic, Meta, Cohere, etc.): Require a
#     Marketplace agreement via CreateFoundationModelAgreement API.
#     Set enable_model_agreement = true to automate this.
#   - Anthropic models additionally require a one-time use case form
#     via PutUseCaseForModelAccess (not yet automatable here).
#
# DESIGN NOTE:
#   Terraform is declarative; model invocation is imperative. We bridge
#   this with terraform_data + local-exec, the idiomatic pattern for
#   one-shot API calls within a Terraform workflow.
#
#   This module uses the Converse API instead of InvokeModel. The Converse
#   API provides a unified request/response format across ALL model families,
#   eliminating the need for model-specific payload schemas.
# ===========================================================================

# ---------------------------------------------------------------------------
# Data: Current AWS account and region
# ---------------------------------------------------------------------------
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# ---------------------------------------------------------------------------
# Locals
# ---------------------------------------------------------------------------
locals {
  model_arn = "arn:aws:bedrock:${data.aws_region.current.name}::foundation-model/${var.model_id}"

  # Detect whether this is an Amazon-owned model (no agreement needed)
  is_amazon_model = startswith(var.model_id, "amazon.")

  output_file = "${path.module}/dist/bedrock-response.json"
}

# ---------------------------------------------------------------------------
# IAM Policy: Bedrock permissions
#
# Grants InvokeModel and Converse on the specific model ARN.
# For third-party models, also grants Marketplace subscription permissions
# needed for the CreateFoundationModelAgreement workflow.
# ---------------------------------------------------------------------------
resource "aws_iam_policy" "bedrock_invoke" {
  name        = "${var.project_name}-bedrock-invoke"
  description = "Allow invocation of Bedrock model: ${var.model_id}"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [
        {
          Sid    = "AllowBedrockInvoke"
          Effect = "Allow"
          Action = [
            "bedrock:InvokeModel",
            "bedrock:Converse",
          ]
          Resource = local.model_arn
        }
      ],
      # Third-party models need Marketplace + agreement permissions
      local.is_amazon_model ? [] : [
        {
          Sid    = "AllowModelAgreement"
          Effect = "Allow"
          Action = [
            "bedrock:CreateFoundationModelAgreement",
            "bedrock:DeleteFoundationModelAgreement",
            "bedrock:ListFoundationModelAgreementOffers",
            "bedrock:GetFoundationModelAvailability",
            "aws-marketplace:Subscribe",
            "aws-marketplace:Unsubscribe",
            "aws-marketplace:ViewSubscriptions",
          ]
          Resource = "*"
        }
      ]
    )
  })

  tags = {
    Name = "${var.project_name}-bedrock-invoke-policy"
  }
}

# ---------------------------------------------------------------------------
# Ensure the dist directory exists
# ---------------------------------------------------------------------------
resource "terraform_data" "dist_dir" {
  provisioner "local-exec" {
    command = "mkdir -p ${path.module}/dist"
  }
}

# ---------------------------------------------------------------------------
# Step 1 (conditional): Create model agreement for third-party models
#
# SKIPPED for Amazon models (Titan, Nova) -- they need no agreement.
#
# For third-party models with enable_model_agreement = true:
#   1. Calls ListFoundationModelAgreementOffers to get the offerToken
#   2. Calls CreateFoundationModelAgreement with that token
#
# Bedrock also supports auto-subscription on first InvokeModel call,
# but that can take up to 15 minutes. Pre-creating avoids the wait.
# ---------------------------------------------------------------------------
resource "terraform_data" "model_agreement" {
  count = var.enable_model_agreement && !local.is_amazon_model ? 1 : 0

  depends_on = [aws_iam_policy.bedrock_invoke]

  triggers_replace = {
    model_id = var.model_id
  }

  provisioner "local-exec" {
    command = <<-EOT
      set -e
      REGION="${data.aws_region.current.name}"
      MODEL_ID="${var.model_id}"

      echo "[1/2] Fetching agreement offers for: $MODEL_ID ..."

      OFFERS=$(aws bedrock list-foundation-model-agreement-offers \
        --model-id "$MODEL_ID" \
        --region "$REGION" \
        --output json 2>&1) || {
        echo "WARNING: Could not list agreement offers."
        echo "The model may already be accessible or use auto-subscription."
        echo "Output: $OFFERS"
        exit 0
      }

      OFFER_TOKEN=$(echo "$OFFERS" | python3 -c "
import sys, json
data = json.load(sys.stdin)
offers = data.get('offers', [])
print(offers[0]['offerToken'] if offers else '')
" 2>/dev/null || echo "")

      if [ -z "$OFFER_TOKEN" ]; then
        echo "No offer token found -- model is likely already accessible."
        exit 0
      fi

      echo "[2/2] Creating foundation model agreement ..."
      aws bedrock create-foundation-model-agreement \
        --model-id "$MODEL_ID" \
        --offer-token "$OFFER_TOKEN" \
        --region "$REGION" 2>&1 || {
        echo "WARNING: Agreement creation returned an error."
        echo "This often means the agreement already exists. Continuing."
      }

      echo "Model agreement step complete."
    EOT

    interpreter = ["/bin/bash", "-c"]
  }
}

# ---------------------------------------------------------------------------
# Step 2: Invoke the model via Converse API
#
# Why Converse instead of InvokeModel?
#   - Unified request format: same JSON structure for all model families.
#   - No need to know model-specific payload schemas (Titan vs Claude vs
#     Llama vs Nova all use different InvokeModel body formats).
#   - Structured output: response always contains output.message.content[].
#   - Token usage is always returned in a consistent usage{} block.
#
# The Converse API call generates the same CloudTrail event that triggers
# the Explore AWS credit activity.
# ---------------------------------------------------------------------------
resource "terraform_data" "invoke_model" {
  depends_on = [
    aws_iam_policy.bedrock_invoke,
    terraform_data.dist_dir,
    terraform_data.model_agreement,
  ]

  triggers_replace = {
    model_id = var.model_id
  }

  provisioner "local-exec" {
    command = <<-EOT
      set -e
      REGION="${data.aws_region.current.name}"
      MODEL_ID="${var.model_id}"

      echo "Invoking Bedrock model via Converse API: $MODEL_ID ..."
      echo "Region: $REGION"

      aws bedrock-runtime converse \
        --model-id "$MODEL_ID" \
        --messages '[{"role":"user","content":[{"text":"Hello from Terraform. Respond with one short sentence confirming this invocation succeeded."}]}]' \
        --inference-config '{"maxTokens":50,"temperature":0.7,"topP":0.9}' \
        --region "$REGION" \
        --output json > "${local.output_file}"

      echo ""
      echo "--- Bedrock Response ---"
      python3 -c "
import json, sys
with open('${local.output_file}') as f:
    data = json.load(f)
output = data.get('output', {}).get('message', {}).get('content', [])
for block in output:
    if 'text' in block:
        print(block['text'])
usage = data.get('usage', {})
print(f'Tokens -- input: {usage.get(\"inputTokens\",\"?\")}, output: {usage.get(\"outputTokens\",\"?\")}')
print(f'Stop reason: {data.get(\"stopReason\",\"unknown\")}')
" 2>/dev/null || cat "${local.output_file}"

      echo ""
      echo "--- Bedrock Converse complete. Also invoking via InvokeModel API ---"

      # InvokeModel uses a model-specific body format (Nova/Titan share this schema)
      aws bedrock-runtime invoke-model \
        --model-id "$MODEL_ID" \
        --body '{"messages":[{"role":"user","content":[{"text":"Hello via InvokeModel."}]}],"inferenceConfig":{"maxTokens":20}}' \
        --content-type "application/json" \
        --accept "application/json" \
        --region "$REGION" \
        "${local.output_file}.invoke_model.json" 2>/dev/null \
        && echo "InvokeModel call succeeded." \
        || echo "InvokeModel call skipped or unsupported for this model (Converse is sufficient)."

      echo ""
      echo "--- Explore AWS: Bedrock Activity Complete ---"
    EOT

    interpreter = ["/bin/bash", "-c"]
  }
}
