#!/usr/bin/env bash
# =============================================================================
#  Darash - upgrade to a newer release image
#
#  Usage:  1. docker load -i darash-church-management-<version>.tar
#          2. edit DARASH_IMAGE in .env
#          3. ./scripts/upgrade.sh
# =============================================================================
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

set -a
# shellcheck disable=SC1091
. ./.env
set +a

echo "==> current image: $(docker compose images web --format '{{.Repository}}:{{.Tag}}' 2>/dev/null || true)"
echo "==> target image : ${DARASH_IMAGE}"

if [[ "${CONFIRM_UPGRADE:-}" != "yes" ]]; then
    read -r -p "Backup and upgrade now? Type 'upgrade' to continue: " answer
    [[ "${answer}" == "upgrade" ]] || { echo "aborted"; exit 1; }
fi

echo "==> backup before upgrade"
./scripts/backup.sh

echo "==> pulling image (ignored for locally loaded images)"
docker compose pull web || true

echo "==> stopping web"
docker compose stop web >/dev/null

echo "==> upgrading the module"
docker compose run --rm -T web \
    odoo -d "${DB_NAME}" -u church_management --stop-after-init

echo "==> starting web"
docker compose up -d web

for _ in $(seq 1 90); do
    if curl -fsS -o /dev/null "http://127.0.0.1:${HTTP_PORT:-8069}/web/health" 2>/dev/null; then
        echo "==> upgrade complete: http://localhost:${HTTP_PORT:-8069}"
        exit 0
    fi
    sleep 2
done

echo "ERROR: web did not become healthy after the upgrade. Check:" >&2
echo "  docker compose logs --tail=200 web" >&2
exit 1
