# Terraform Validation

The GitHub Actions workflow checks Terraform formatting and
configuration validity before running Terraform plan and
apply operations against LocalStack.

Local validation commands:

- terraform fmt -check -recursive
- terraform init -backend=false
- terraform validate
