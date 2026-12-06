#!/usr/bin/env bash
# =============================================================================
#  Darash - restore a backup made by backup.sh
#
#  DESTRUCTIVE: replaces the current database and filestore.
#  Usage:  ./scripts/restore.sh backups/db-20260112-020000.dump.gz \
#                              backups/filestore-20260112-020000.tar.gz
# =============================================================================
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

if [[ $# -ne 2 ]]; then
    echo "usage: $0 <db-*.dump.gz> <filestore-*.tar.gz>" >&2
    exit 2
fi

db_file="$1"
fs_file="$2"
for file in "${db_file}" "${fs_file}"; do
    if [[ ! -f "${file}" ]]; then
        echo "ERROR: ${file} not found" >&2
        exit 1
    fi
done

set -a
# shellcheck disable=SC1091
. ./.env
set +a

echo "This will REPLACE database '${DB_NAME}' and the filestore of the running instance."
read -r -p "Type 'restore' to continue: " confirmation
if [[ "${confirmation}" != "restore" ]]; then
    echo "aborted"
    exit 1
fi

echo "==> stopping the web container"
docker compose stop web >/dev/null

echo "==> restoring the database"
gunzip -c "${db_file}" \
    | docker compose exec -T db pg_restore \
        -U "${DB_USER}" -d "${DB_NAME}" --clean --if-exists --no-owner --no-acl

echo "==> restoring the filestore"
# The web service is stopped at this point, so use a one-off container that
# mounts the same filestore volume instead of `docker compose exec`.
docker compose run --rm --no-deps -T --entrypoint sh web \
    -c 'rm -rf /var/lib/odoo/filestore && tar xzf - -C /var/lib/odoo' \
    < "${fs_file}"

echo "==> starting the web container"
docker compose start web >/dev/null

echo "restore complete - open http://localhost:${HTTP_PORT:-8069} and verify the data"
