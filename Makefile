.PHONY: init plan apply destroy fmt validate lint clean help

# Default target
help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'

# ---------------------------------------------------------------------------
# Core Terraform commands
# ---------------------------------------------------------------------------

init: ## Initialize Terraform (download providers and modules)
	terraform init

plan: ## Preview changes without applying
	terraform plan

apply: ## Apply all modules (provisions all 5 activities)
	terraform apply

destroy: ## Destroy all resources (run after credits are confirmed)
	terraform destroy

# ---------------------------------------------------------------------------
# Quality checks
# ---------------------------------------------------------------------------

fmt: ## Format all Terraform files
	terraform fmt -recursive

fmt-check: ## Check formatting without modifying files
	terraform fmt -check -recursive -diff

validate: init ## Validate Terraform configuration
	terraform validate

lint: ## Run TFLint static analysis
	tflint --init
	tflint --recursive --config .tflint.hcl

check: fmt-check validate lint ## Run all quality checks

# ---------------------------------------------------------------------------
# Per-module targets
# ---------------------------------------------------------------------------

apply-ec2: ## Apply only the EC2 module
	terraform apply -target=module.ec2_instance

apply-budgets: ## Apply only the AWS Budgets module
	terraform apply -target=module.aws_budgets

apply-rds: ## Apply only the RDS module
	terraform apply -target=module.rds_database

apply-lambda: ## Apply only the Lambda module
	terraform apply -target=module.lambda_webapp

apply-bedrock: ## Apply only the Bedrock module
	terraform apply -target=module.bedrock_foundation

# ---------------------------------------------------------------------------
# Utilities
# ---------------------------------------------------------------------------

clean: ## Remove local Terraform cache and build artifacts
	rm -rf .terraform
	rm -rf modules/04-lambda-webapp/dist
	rm -rf modules/05-bedrock-foundation/dist
	find . -name ".terraform" -type d -exec rm -rf {} + 2>/dev/null || true
	find . -name ".terraform.lock.hcl" -delete 2>/dev/null || true

pre-commit: ## Install and run pre-commit hooks
	pre-commit install
	pre-commit run --all-files

outputs: ## Show all Terraform outputs
	terraform output
