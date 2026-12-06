#!/usr/bin/env bash
# =============================================================================
#  Darash - prove the release contains no Python source or bytecode
#
#  Expected output:
#      .py files (manifest excluded): 0
#      .pyc files:                    0
#      .so modules:                   62
#
#  Usage:  ./scripts/verify-image.sh
# =============================================================================
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

set -a
# shellcheck disable=SC1091
. ./.env
set +a

echo "image: ${DARASH_IMAGE}"
echo
docker compose run --rm --no-deps -T --entrypoint sh web -c '
    py=$(find /mnt/extra-addons -name "*.py" ! -name "__manifest__.py" | wc -l)
    pyc=$(find /mnt/extra-addons -name "*.pyc" | wc -l)
    so=$(find /mnt/extra-addons -name "*.so" | wc -l)
    echo ".py files (manifest excluded): $py"
    echo ".pyc files:                    $pyc"
    echo ".so modules:                   $so"
    echo
    if [ "$py" -eq 0 ] && [ "$pyc" -eq 0 ] && [ "$so" -gt 0 ]; then
        echo "PASS: compiled release, no Python source, no bytecode"
    else
        echo "FAIL: unexpected Python artefacts"
        exit 1
    fi
'
