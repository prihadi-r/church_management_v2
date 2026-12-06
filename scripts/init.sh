#!/usr/bin/env bash
# =============================================================================
#  Darash - create the database, install the module, set the admin password
#
#  Idempotent: safe to run again. The module is installed without demo data.
#  Usage:  ./scripts/init.sh
# =============================================================================
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

if [[ ! -f .env ]]; then
    echo "ERROR: .env not found. Run ./scripts/setup.sh first." >&2
    exit 1
fi

set -a
# shellcheck disable=SC1091
. ./.env
set +a

conf="/var/lib/odoo/darash.conf"   # rendered by the image entrypoint

wait_for_db() {
    local tries=0
    until docker compose exec -T db pg_isready -U "${DB_USER}" -d "${DB_NAME}" >/dev/null 2>&1; do
        tries=$((tries + 1))
        if [[ ${tries} -gt 60 ]]; then
            echo "ERROR: PostgreSQL did not become ready." >&2
            exit 1
        fi
        sleep 2
    done
}

echo "==> waiting for PostgreSQL"
wait_for_db

echo "==> stopping the web container (single-writer install)"
docker compose stop web >/dev/null

state="$(docker compose exec -T db psql -U "${DB_USER}" -d "${DB_NAME}" -tAc \
    "select state from ir_module_module where name='church_management'" 2>/dev/null || true)"
if [[ "${state}" == "installed" ]]; then
    echo "==> church_management already installed, skipping the install step"
else
    echo "==> installing church_management in database '${DB_NAME}' (this takes a few minutes)"
    docker compose run --rm -T web \
        odoo -d "${DB_NAME}" -i church_management --without-demo=all --stop-after-init
fi

echo "==> setting the administrator account"
docker compose run --rm -T \
    -e DARASH_ADMIN_LOGIN="${ADMIN_LOGIN:-admin}" \
    -e DARASH_ADMIN_PASSWORD="${ADMIN_PASSWORD}" \
    web odoo shell -d "${DB_NAME}" --no-http <<'PY'
import os

login = os.environ.get("DARASH_ADMIN_LOGIN", "admin")
password = os.environ["DARASH_ADMIN_PASSWORD"]
admin = env.ref("base.user_admin")
admin.write({"login": login, "password": password})

# The Darash menus and ACLs are group based. Give the installing administrator
# Full Access so the application is usable right after init.sh.
full_access = env.ref("church_management.group_church_full_access")
admin.write({"groups_id": [(4, full_access.id)]})

env.cr.commit()
print(f"administrator login set to: {login} (Church Management: Full Access)")
PY

echo "==> starting the web container"
docker compose start web >/dev/null

for _ in $(seq 1 90); do
    if curl -fsS -o /dev/null "http://127.0.0.1:${HTTP_PORT:-8069}/web/health" 2>/dev/null; then
        break
    fi
    sleep 2
done

echo
echo "============================================================"
echo "  Darash is ready"
echo "  URL      : http://localhost:${HTTP_PORT:-8069}"
echo "  Login    : ${ADMIN_LOGIN:-admin}"
echo "  Password : ${ADMIN_PASSWORD}"
echo "============================================================"
echo "Change this password after the first login (Preferences -> Account Security)."
echo "Put a TLS reverse proxy in front of the port before exposing it publicly."
