#!/usr/bin/env bash
set -euo pipefail

ARCHIVE_PATH="${1:?Usage: $0 /path/to/gitea_backup.tar.gz}"
TMP_DIR="/tmp/gitea_restore"

rm -rf "$TMP_DIR"
mkdir -p "$TMP_DIR"
tar -xzf "$ARCHIVE_PATH" -C "$TMP_DIR"

docker exec -i gitea-db psql -U gitea -d gitea < "${TMP_DIR}"/gitea_db_*.sql
echo "Database restored from $ARCHIVE_PATH"
