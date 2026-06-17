#!/usr/bin/env bash
set -euo pipefail

TERRAFORM_DIR="$(dirname "$0")/../terraform"

echo "This will destroy all AWS resources managed by Terraform."
read -rp "Type 'yes' to confirm: " confirm
[[ "$confirm" == "yes" ]] || { echo "Aborted."; exit 0; }

cd "$TERRAFORM_DIR"
terraform init -backend-config=backend.hcl -reconfigure
terraform destroy
