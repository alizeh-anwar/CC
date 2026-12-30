#!/usr/bin/env bash
# Runs on the server: restores one chosen backup after confirmation
set -euo pipefail
export PATH="$PATH:/snap/bin"
. /etc/gitea-backup.conf
if [ $# -ne 1 ]; then
  echo "Usage: restore-gitea.sh <backup-file-name>"
  echo "Available backups:"
  aws s3 ls "s3://$BUCKET/backups/"
  exit 1
fi
NAME=$1
read -r -p "This REPLACES all Gitea data with $NAME. Type RESTORE to continue: " answer
[ "$answer" = "RESTORE" ] || { echo "Cancelled"; exit 1; }

TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
aws s3 cp --only-show-errors "s3://$BUCKET/backups/$NAME" "$TMP/$NAME"
tar -C "$TMP" -xzf "$TMP/$NAME" db.sql data.tar
tar -tf "$TMP/data.tar" >/dev/null
DATA=$(docker volume inspect gitea_gitea_data -f '{{.Mountpoint}}')
[ -n "$DATA" ]

docker stop gitea >/dev/null
find "$DATA" -mindepth 1 -delete
tar -C "$DATA" -xpf "$TMP/data.tar"
docker exec -i gitea-db psql -q -U gitea -d gitea -v ON_ERROR_STOP=1 --single-transaction < "$TMP/db.sql" >/dev/null
docker start gitea >/dev/null
for i in $(seq 1 30); do curl -sf http://127.0.0.1:3000/api/healthz >/dev/null && break; sleep 3; done

. /opt/gitea/.env
docker exec -u git gitea gitea admin user change-password --username gitadmin \
  --password "$GITEA_ADMIN_PASSWORD" --must-change-password=false >/dev/null
echo "$(date '+%F %T') RESTORED $NAME" | tee -a /var/log/gitea-backup.log
