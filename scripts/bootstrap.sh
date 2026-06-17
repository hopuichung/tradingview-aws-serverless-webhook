#!/usr/bin/env bash
set -euo pipefail

TERRAFORM_DIR="$(dirname "$0")/../terraform"
BACKEND_HCL="$TERRAFORM_DIR/backend.hcl"

if [[ -f "$BACKEND_HCL" ]]; then
  echo "backend.hcl already exists — nothing to do."
  echo "Next: ./scripts/setup-tfvars.sh && ./scripts/deploy.sh"
  exit 0
fi

echo ""
echo "Is this a new deployment or are you connecting to an existing one?"
echo "  1) New — create S3 bucket and DynamoDB table"
echo "  2) Existing — connect to already-created bucket (e.g. cloned repo on new machine)"
read -rp "Choice [1/2]: " choice

read -rp "AWS region [eu-west-1]: " REGION
REGION="${REGION:-eu-west-1}"

if [[ "$choice" == "2" ]]; then
  read -rp "S3 bucket name: " BUCKET
  read -rp "DynamoDB table name: " TABLE

  cat > "$BACKEND_HCL" <<EOF
bucket         = "$BUCKET"
key            = "tradingview-webhook/terraform.tfstate"
region         = "$REGION"
dynamodb_table = "$TABLE"
encrypt        = true
EOF

  echo ""
  echo "backend.hcl written. Next: ./scripts/setup-tfvars.sh && ./scripts/deploy.sh"
  exit 0
fi

echo ""
echo "==> Detecting AWS account ID"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "    Account: $ACCOUNT_ID"

BUCKET="tfstate-tradingview-webhook-${ACCOUNT_ID}"
TABLE="tfstate-tradingview-webhook-lock"

echo ""
echo "==> Creating S3 bucket: $BUCKET"
if [[ "$REGION" == "us-east-1" ]]; then
  aws s3api create-bucket --bucket "$BUCKET" --region "$REGION"
else
  aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" \
    --create-bucket-configuration LocationConstraint="$REGION"
fi

aws s3api put-bucket-versioning --bucket "$BUCKET" \
  --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption --bucket "$BUCKET" \
  --server-side-encryption-configuration '{
    "Rules": [{"ApplyServerSideEncryptionByDefault": {"SSEAlgorithm": "AES256"}}]
  }'

echo "==> Creating DynamoDB lock table: $TABLE"
aws dynamodb create-table \
  --table-name "$TABLE" \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region "$REGION"

cat > "$BACKEND_HCL" <<EOF
bucket         = "$BUCKET"
key            = "tradingview-webhook/terraform.tfstate"
region         = "$REGION"
dynamodb_table = "$TABLE"
encrypt        = true
EOF

echo ""
echo "Done. backend.hcl written (gitignored — do not commit)."
echo ""
echo "Share the bucket and table names with collaborators so they can run bootstrap.sh (option 2):"
echo "  Bucket: $BUCKET"
echo "  Table:  $TABLE"
echo "  Region: $REGION"
echo ""
echo "Next: ./scripts/setup-tfvars.sh && ./scripts/deploy.sh"
