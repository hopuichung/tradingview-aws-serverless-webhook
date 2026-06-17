#!/usr/bin/env bash
set -euo pipefail

TERRAFORM_DIR="$(dirname "$0")/../terraform"

if [[ ! -f "$TERRAFORM_DIR/terraform.tfvars" ]]; then
  echo "terraform.tfvars not found. Run scripts/setup-tfvars.sh first."
  exit 1
fi

if [[ ! -f "$TERRAFORM_DIR/backend.hcl" ]]; then
  echo "backend.hcl not found. Run scripts/bootstrap.sh first."
  exit 1
fi

cd "$TERRAFORM_DIR"

echo "==> terraform init"
terraform init -backend-config=backend.hcl

echo ""
echo "==> terraform apply"
terraform apply
