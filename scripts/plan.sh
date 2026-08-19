# Optional: plan without applying. Needs az login + terraform.tfvars.
set -euo pipefail
terraform fmt -recursive
terraform init -backend=false
terraform validate
terraform plan -input=false
