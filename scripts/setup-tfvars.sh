#!/usr/bin/env bash
set -euo pipefail

TFVARS="$(dirname "$0")/../terraform/terraform.tfvars"

if [[ -f "$TFVARS" ]]; then
  read -rp "terraform.tfvars already exists. Overwrite? [y/N] " confirm
  [[ "$confirm" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 0; }
fi

echo ""
echo "Enter values for terraform.tfvars"
echo "(secret inputs are hidden)"
echo ""

read -rsp "webhook_secret (token TradingView sends in payload): " webhook_secret; echo
read -rsp "telegram_bot_token: " telegram_bot_token; echo
read -rp  "telegram_chat_id: " telegram_chat_id
read -rp  "aws_region [ap-east-1]: " aws_region
aws_region="${aws_region:-ap-east-1}"

cat > "$TFVARS" <<EOF
webhook_secret     = "$webhook_secret"
telegram_bot_token = "$telegram_bot_token"
telegram_chat_id   = "$telegram_chat_id"
aws_region         = "$aws_region"
EOF

echo ""
echo "Written to terraform/terraform.tfvars"
