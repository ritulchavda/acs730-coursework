# Terraform Validation

Run the following commands to verify the configuration.

    terraform fmt -check -recursive
    terraform init -backend=false
    terraform validate

The LocalStack workflow verifies Terraform plan and apply.
