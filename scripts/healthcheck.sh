#!/usr/bin/env bash
# =============================================================================
#  Darash - quick health report
#  Usage:  ./scripts/healthcheck.sh
# =============================================================================
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

set -a
# shellcheck disable=SC1091
. ./.env
set +a

port="${HTTP_PORT:-8069}"
status=0

echo "== containers =="
docker compose ps

echo
echo "== HTTP /web/health =="
if body="$(curl -fsS --max-time 10 "http://127.0.0.1:${port}/web/health" 2>/dev/null)"; then
    echo "${body}"
else
    echo "UNREACHABLE on port ${port}"
    status=1
fi

echo
echo "== database =="
if docker compose exec -T db pg_isready -U "${DB_USER}" -d "${DB_NAME}"; then
    :
else
    status=1
fi

echo
echo "== last errors in the web log =="
docker compose logs --since 15m web 2>/dev/null | grep -E "ERROR|CRITICAL|Traceback" | tail -10 || true

echo
echo "== disk =="
df -h . | tail -1
docker system df --format 'table {{.Type}}\t{{.Size}}\t{{.Reclaimable}}' 2>/dev/null || true

exit "${status}"
