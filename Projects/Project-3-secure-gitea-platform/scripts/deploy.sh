#!/usr/bin/env bash
# One command: build AWS, configure the server, restore the latest local backup
set -euo pipefail
cd "$(dirname "$0")/.."
export TF_VAR_admin_cidr="$(curl -s https://checkip.amazonaws.com)/32"
SSH=(ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new -i ~/.ssh/project3)

terraform -chdir=terraform init -input=false
terraform -chdir=terraform apply "$@"
bash scripts/gen-inventory.sh
IP=$(terraform -chdir=terraform output -raw public_ip)
BUCKET=$(terraform -chdir=terraform output -raw bucket_name)

echo "Waiting for server $IP ..."
until "${SSH[@]}" ubuntu@"$IP" "cloud-init status --wait >/dev/null || true"; do sleep 10; done
(cd ansible && ansible-playbook -i inventory.ini site.yml)

LATEST=$(ls backups/gitea_backup_*.tar.gz 2>/dev/null | sort | tail -1 || true)
if [ -n "$LATEST" ]; then
  NAME=$(basename "$LATEST")
  aws s3 cp --only-show-errors "$LATEST" "s3://$BUCKET/backups/$NAME"
  echo RESTORE | "${SSH[@]}" ubuntu@"$IP" "sudo restore-gitea.sh $NAME"
fi
echo "Done: https://$IP"
