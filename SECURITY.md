# Security Policy

## Reporting a Vulnerability

If you discover a security issue in this project, please report it responsibly.

**Do NOT open a public GitHub issue for security vulnerabilities.**

Instead, email the maintainer directly or use GitHub's private vulnerability
reporting feature (Security tab -> Report a vulnerability).

## Scope

This project provisions AWS resources. Security considerations include:

- **Secrets in state files**: Terraform state may contain the RDS master
  password in plaintext. Always use remote state with encryption (S3 + KMS)
  in shared environments. Never commit `.tfstate` files.

- **terraform.tfvars**: Contains your RDS password and email. This file is
  in `.gitignore` by default. Never commit it.

- **IAM policies**: Modules create least-privilege policies scoped to specific
  resource ARNs. Review them before applying if your account has sensitive
  workloads.

- **Security groups**: The EC2 module opens port 22 (SSH) to `0.0.0.0/0` for
  learning simplicity. In production or shared accounts, restrict the CIDR
  to your IP address.

- **RDS accessibility**: The RDS instance is set to `publicly_accessible = false`.
  Ingress is limited to the VPC CIDR. Do not change this unless you understand
  the implications.

## Best Practices for Users

- Use a **dedicated AWS account** for this project, not your production account.
- Run `terraform destroy` promptly after credits are confirmed.
- Enable MFA on the AWS account used for this project.
- Rotate credentials if you suspect they have been exposed.
- Do not store AWS access keys in the repository or in terraform.tfvars.
  Use `aws configure`, environment variables, or IAM roles instead.

## Dependencies

This project depends on:

- **hashicorp/aws** provider (~> 5.0)
- **hashicorp/archive** provider (~> 2.4)
- **AWS CLI v2** (for Bedrock module local-exec)

Keep these updated. Run `terraform init -upgrade` periodically to pull
provider patches.
