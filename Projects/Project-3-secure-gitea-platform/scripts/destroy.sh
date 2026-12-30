#!/usr/bin/env bash
# One command: back up, keep a local copy, then destroy AWS resources
set -euo pipefail
cd "$(dirname "$0")/.."
export TF_VAR_admin_cidr="$(curl -s https://checkip.amazonaws.com)/32"
IP=$(terraform -chdir=terraform output -raw public_ip)
BUCKET=$(terraform -chdir=terraform output -raw bucket_name)

ssh -o ConnectTimeout=10 -i ~/.ssh/project3 ubuntu@"$IP" "sudo backup-gitea.sh"
NAME=$(aws s3 ls "s3://$BUCKET/backups/" | awk '{print $4}' | sort | tail -1)
mkdir -p backups
aws s3 cp --only-show-errors "s3://$BUCKET/backups/$NAME" "backups/$NAME"
echo "Local copy saved: backups/$NAME"

terraform -chdir=terraform destroy "$@"
