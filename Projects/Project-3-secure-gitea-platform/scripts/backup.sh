#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="/opt/backups"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
S3_BUCKET="${S3_BUCKET:-project3-gitea-dev-backup-961394077310}"
BACKUP_NAME="gitea_backup_${TIMESTAMP}"

mkdir -p "$BACKUP_DIR"

echo "[1/3] Dumping PostgreSQL database..."
docker exec gitea-db pg_dump -U gitea gitea > "${BACKUP_DIR}/gitea_db_${TIMESTAMP}.sql"

echo "[2/3] Creating archive..."
tar -czf "${BACKUP_DIR}/${BACKUP_NAME}.tar.gz" -C /opt/gitea . -C "$BACKUP_DIR" "gitea_db_${TIMESTAMP}.sql"

echo "[3/3] Uploading to S3..."
aws s3 cp "${BACKUP_DIR}/${BACKUP_NAME}.tar.gz" "s3://${S3_BUCKET}/backups/${BACKUP_NAME}.tar.gz"

rm -f "${BACKUP_DIR}/gitea_db_${TIMESTAMP}.sql"
echo "Backup complete: ${BACKUP_DIR}/${BACKUP_NAME}.tar.gz"
