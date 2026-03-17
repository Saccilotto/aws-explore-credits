# AWS Explore Credits -- Terraform Automation

> Provision all 5 "Explore AWS" credit activities with a single `terraform apply`.
> Earn **$100 USD in activity credits** on new accounts while learning
> infrastructure-as-code best practices.

## Overview

Since **July 15, 2025**, new AWS accounts receive **$100 in sign-up credits**
automatically, plus up to **$100 more** by completing five hands-on activities
through the "Explore AWS" program -- totaling **$200 in credits**.

This project automates every activity using Terraform, so you can:

- **Learn Terraform** with real, production-relevant AWS services.
- **Earn all $100 in activity credits** systematically via IaC.
- **Destroy everything** cleanly after credits are granted (no surprise bills).

## Eligibility

- **New AWS accounts** created after July 15, 2025 (personal or business).
- Activities must be completed within **6 months** of account creation.
- Credits expire **12 months** from the account creation date.
- **WARNING:** Activities expire immediately if the account joins an AWS
  Organization or sets up AWS Control Tower. Complete all 5 first.

## Activities Covered

Each activity is triggered by a specific AWS API call -- not a console-only
action. Terraform calls the same APIs, so every module here triggers the
credit as if you did it by hand.

| # | Activity                              | Credits | Trigger (API)                | Module                     |
|---|---------------------------------------|---------|------------------------------|----------------------------|
| 1 | Launch an instance using EC2          | $20     | `RunInstances`               | `modules/01-ec2-instance`  |
| 2 | Set up a cost budget using AWS Budgets| $20     | `CreateBudget`               | `modules/02-aws-budgets`   |
| 3 | Create an Aurora or RDS database      | $20     | `CreateDBInstance`           | `modules/03-rds-database`  |
| 4 | Create a web app using AWS Lambda     | $20     | `CreateFunction` + `CreateFunctionUrlConfig` | `modules/04-lambda-webapp` |
| 5 | Use a foundation model in Amazon Bedrock | $20  | `Converse` / `InvokeModel`   | `modules/05-bedrock-foundation` |

## Prerequisites

- **Terraform** >= 1.5.0
- **AWS CLI v2** configured with credentials (`aws configure`)
- A **new AWS account** enrolled in the "Explore AWS" program
- The account must **NOT** be part of an AWS Organization (credits expire if joined)

## Quick Start

```bash
# 1. Clone
git clone https://github.com/<your-user>/aws-explore-credits.git
cd aws-explore-credits

# 2. Edit variables
# Update terraform.tfvars with your email, region, RDS password, etc.

# 3. Initialize
terraform init

# 4. Preview
terraform plan

# 5. Apply -- provisions all 5 activities
terraform apply

# 6. Verify credits in the AWS Console (Explore AWS widget, ~10-30 min)

# 7. Destroy to avoid costs
terraform destroy
```

## Recommended Order

For minimum friction, activities are best completed in this sequence:

1. **AWS Budgets** -- free, instant, also protects you from runaway costs
2. **EC2** -- free-tier eligible, launches in seconds
3. **Lambda + Function URL** -- free-tier eligible, deploys in seconds
4. **RDS** -- free-tier eligible but takes 5-15 min to provision
5. **Bedrock** -- costs fractions of a cent, Amazon models need zero setup

The root module applies all five simultaneously, but if you prefer step-by-step:

```bash
cd modules/02-aws-budgets
terraform init && terraform apply -var="project_name=explore-aws" -var="alert_email=you@example.com"
```

## Module-by-Module Deployment

Each module can be applied independently. Check each module's
`main.tf`, `variables.tf`, and `outputs.tf` for standalone usage details.

## Key Design Decisions

**Lambda: Function URL (not API Gateway)**
The Explore AWS activity specifically requires a Lambda function with a
Function URL. API Gateway is not required and would add unnecessary cost
and complexity.

**Bedrock: Converse API (not InvokeModel)**
The Converse API provides a unified request/response format across all
model families. No need to know Titan vs Claude vs Llama payload schemas.
Amazon models (Titan, Nova) require zero setup -- no agreements, no console
steps, just invoke.

**Bedrock: Automated Model Agreements**
For third-party models (Meta Llama, Anthropic Claude, etc.), set
`bedrock_enable_model_agreement = true` to automate the Marketplace
subscription via the `CreateFoundationModelAgreement` API. Not needed
for Amazon models.

## Cost Awareness

This project is designed to be **cost-minimal**:

- EC2 uses `t2.micro` (free-tier eligible: 750 hrs/mo for 12 months).
- RDS uses `db.t3.micro` with 20 GB gp3 (free-tier eligible).
- Lambda is billed per-invocation (free-tier: 1M requests/mo).
- Bedrock Titan Text Lite costs ~$0.0003 per invocation.
- AWS Budgets: first 2 budgets are free per account.

**IMPORTANT:** Always run `terraform destroy` after credits are confirmed.
The Budgets module itself alerts you if spending exceeds thresholds.

Costs vary by region and runtime duration. Review pricing in the AWS
Pricing Calculator before applying.

## Project Structure

```
aws-explore-credits/
|-- README.md                  # You are here
|-- main.tf                    # Root orchestrator (calls all modules)
|-- variables.tf               # Shared input variables
|-- outputs.tf                 # Aggregated outputs
|-- providers.tf               # AWS provider configuration
|-- terraform.tfvars           # Environment-specific input values
|-- modules/
|   |-- 01-ec2-instance/       # Activity: Launch an EC2 instance
|   |-- 02-aws-budgets/        # Activity: Set up cost budgets
|   |-- 03-rds-database/       # Activity: Create an RDS database
|   |-- 04-lambda-webapp/      # Activity: Lambda + Function URL web app
|   |-- 05-bedrock-foundation/ # Activity: Invoke a Bedrock model
```

## Contributing

Contributions welcome. Please open an issue before submitting a PR for
major changes.

## License

MIT -- see [LICENSE](LICENSE).

## Disclaimer

This project is not affiliated with or endorsed by Amazon Web Services.
Credit availability depends on your account's enrollment in the "Explore AWS"
program and may change without notice. Always verify eligibility in your
AWS console. Activities expire if the account joins an AWS Organization.
