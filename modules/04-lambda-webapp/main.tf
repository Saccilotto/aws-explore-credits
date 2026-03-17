# ===========================================================================
# Module: 04-lambda-webapp
# Activity: "Create a web app using AWS Lambda"
#
# Triggers CreateFunction + CreateFunctionUrlConfig API calls, which satisfy
# the Explore AWS credit activity. Uses a Function URL (no API Gateway needed).
# ===========================================================================

locals {
  function_name = "${var.project_name}-webapp"
  handler_code  = <<-PYTHON
import json

def handler(event, context):
    return {
        "statusCode": 200,
        "headers": {"Content-Type": "text/html"},
        "body": "<h1>Explore AWS -- Lambda Web App</h1><p>Terraform deployed this function.</p>"
    }
PYTHON
}

# ---------------------------------------------------------------------------
# Inline deployment package (zip the handler at apply time)
# ---------------------------------------------------------------------------
data "archive_file" "handler" {
  type        = "zip"
  output_path = "${path.module}/dist/handler.zip"

  source {
    content  = local.handler_code
    filename = "handler.py"
  }
}

# ---------------------------------------------------------------------------
# IAM Role for Lambda execution
# ---------------------------------------------------------------------------
resource "aws_iam_role" "lambda" {
  name = "${local.function_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = {
    Name = "${local.function_name}-role"
  }
}

resource "aws_iam_role_policy_attachment" "basic_execution" {
  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# ---------------------------------------------------------------------------
# Lambda Function
# ---------------------------------------------------------------------------
resource "aws_lambda_function" "webapp" {
  function_name    = local.function_name
  role             = aws_iam_role.lambda.arn
  runtime          = var.runtime
  handler          = "handler.handler"
  filename         = data.archive_file.handler.output_path
  source_code_hash = data.archive_file.handler.output_base64sha256

  tags = {
    Name = local.function_name
  }

  depends_on = [aws_iam_role_policy_attachment.basic_execution]
}

# ---------------------------------------------------------------------------
# Function URL (satisfies the CreateFunctionUrlConfig credit trigger)
# ---------------------------------------------------------------------------
resource "aws_lambda_function_url" "webapp" {
  function_name      = aws_lambda_function.webapp.function_name
  authorization_type = "NONE"
}
