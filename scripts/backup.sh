#!/usr/bin/env bash
# =============================================================================
#  Darash - consistent backup (database + filestore)
#
#  Writes two files into ./backups:
#      db-<timestamp>.dump.gz        PostgreSQL custom-format dump
#      filestore-<timestamp>.tar.gz  attachments / images / sessions
#  Keeps the last BACKUP_KEEP_DAYS days (default 14).
#
#  Usage:  ./scripts/backup.sh
# =============================================================================
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

set -a
# shellcheck disable=SC1091
. ./.env
set +a

keep_days="${BACKUP_KEEP_DAYS:-14}"
stamp="$(date +%Y%m%d-%H%M%S)"
mkdir -p backups
chmod 700 backups

echo "==> database dump"
docker compose exec -T db pg_dump \
    -U "${DB_USER}" -d "${DB_NAME}" -Fc \
    | gzip -9 > "backups/db-${stamp}.dump.gz"

echo "==> filestore archive"
docker compose exec -T web \
    tar czf - -C /var/lib/odoo filestore \
    > "backups/filestore-${stamp}.tar.gz"

# A dump smaller than 1 KB is a failed dump, not a backup.
if [[ "$(stat -c '%s' "backups/db-${stamp}.dump.gz")" -lt 1024 ]]; then
    echo "ERROR: database dump looks empty; check 'docker compose logs db'." >&2
    exit 1
fi

find backups -maxdepth 1 -type f \
    \( -name 'db-*.dump.gz' -o -name 'filestore-*.tar.gz' \) \
    -mtime "+${keep_days}" -delete

echo "==> backup complete"
ls -lh "backups/db-${stamp}.dump.gz" "backups/filestore-${stamp}.tar.gz"
echo
echo "Copy these files off the server. A backup on the same disk is not a backup."
