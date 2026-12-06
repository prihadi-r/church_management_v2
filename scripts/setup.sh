#!/usr/bin/env bash
# =============================================================================
#  Darash - one-time server setup
#
#  - creates .env with fresh random passwords (never reused, never committed)
#  - loads the image from a .tar next to this package when it is not present
#  - starts PostgreSQL + Darash and waits until the web UI answers
#
#  Usage:  ./scripts/setup.sh
# =============================================================================
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

if ! command -v docker >/dev/null 2>&1; then
    echo "ERROR: Docker is not installed. See https://docs.docker.com/engine/install/" >&2
    exit 1
fi
if ! docker compose version >/dev/null 2>&1; then
    echo "ERROR: Docker Compose v2 is required (docker compose)." >&2
    exit 1
fi
if ! docker info >/dev/null 2>&1; then
    echo "ERROR: cannot talk to the Docker daemon. Is it running, and is this user in the 'docker' group?" >&2
    exit 1
fi

umask 077
if [[ -f .env ]]; then
    echo "==> .env already exists, keeping current secrets"
else
    echo "==> creating .env with random passwords"
    cp .env.example .env
    db_pass="$(openssl rand -hex 20)"
    master_pass="$(openssl rand -hex 20)"
    admin_pass="$(openssl rand -hex 12)"
    sed -i "s/^DB_PASSWORD=.*/DB_PASSWORD=${db_pass}/" .env
    sed -i "s/^ADMIN_PASSWD=.*/ADMIN_PASSWD=${master_pass}/" .env
    sed -i "s/^ADMIN_PASSWORD=.*/ADMIN_PASSWORD=${admin_pass}/" .env
    chmod 600 .env
fi

mkdir -p backups
chmod 700 backups

set -a
# shellcheck disable=SC1091
. ./.env
set +a

image="${DARASH_IMAGE:-darash/church-management:2.3.0}"
if ! docker image inspect "${image}" >/dev/null 2>&1; then
    tarball="$(ls -1 darash-church-management-*.tar.gz 2>/dev/null | head -n 1 || true)"
    if [[ -n "${tarball}" ]]; then
        echo "==> loading image from ${tarball}"
        docker load -i "${tarball}"
    else
        echo "ERROR: image ${image} not found and no darash-church-management-*.tar.gz in" >&2
        echo "       $(pwd). Load the image first: docker load -i <file>.tar" >&2
        exit 1
    fi
fi

echo "==> starting containers"
docker compose up -d

echo "==> waiting for the Odoo server to accept connections on port ${HTTP_PORT:-8069} ..."
# Before scripts/init.sh runs there is no schema yet, so /web/health answers
# 500; any HTTP response proves the server process is up.
for _ in $(seq 1 90); do
    if curl -sS -o /dev/null --max-time 5 "http://127.0.0.1:${HTTP_PORT:-8069}/web/health" 2>/dev/null; then
        echo "==> containers are running: http://localhost:${HTTP_PORT:-8069}"
        echo
        echo "Next step: ./scripts/init.sh   (creates the database and installs the module)"
        exit 0
    fi
    sleep 2
done

docker compose ps
docker compose logs --tail=60 web
echo "ERROR: the web container did not become healthy in time." >&2
exit 1
