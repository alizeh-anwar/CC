#!/usr/bin/env bash
# Runs on the server: backs up Gitea repositories + database to S3
set -euo pipefail
export PATH="$PATH:/snap/bin"
. /etc/gitea-backup.conf
NAME="gitea_backup_$(date +%Y%m%d_%H%M%S).tar.gz"
TMP=$(mktemp -d)
log() { echo "$(date '+%F %T') $*" | tee -a /var/log/gitea-backup.log; }
finish() {
  code=$?
  docker start gitea >/dev/null
  rm -rf "$TMP"
  [ "$code" -eq 0 ] || log "FAILED: backup $NAME (exit $code)"
}
trap finish EXIT

log "Starting backup $NAME"
DATA=$(docker volume inspect gitea_gitea_data -f '{{.Mountpoint}}')
docker stop gitea >/dev/null
docker exec gitea-db pg_dump -U gitea --clean --if-exists gitea > "$TMP/db.sql"
tar -C "$DATA" -cf "$TMP/data.tar" .
tar -C "$TMP" -czf "$TMP/$NAME" db.sql data.tar
aws s3 cp --only-show-errors "$TMP/$NAME" "s3://$BUCKET/backups/$NAME"
log "SUCCESS: s3://$BUCKET/backups/$NAME"
