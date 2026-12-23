#!/bin/bash
# IceStore start script for Tracks.
#
#   - /data/secrets.env: SECRET_KEY_BASE, made on first start.
#   - the SQLite database in /data, migrated on every start.
# Then upstream's entrypoint runs the Rails server.
set -euo pipefail

mkdir -p /data
SECRETS=/data/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"
if ! grep -q '^SECRET_KEY_BASE=' "$SECRETS"; then
  echo "SECRET_KEY_BASE=$(head -c 64 /dev/urandom | od -An -tx1 | tr -d ' \n')" >> "$SECRETS"
  echo "[icestore] first start: made SECRET_KEY_BASE"
fi
if [ -z "${SECRET_KEY_BASE:-}" ]; then
  SECRET_KEY_BASE=$(sed -n 's/^SECRET_KEY_BASE=//p' "$SECRETS")
fi
export SECRET_KEY_BASE

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  echo "[icestore] dry run: secret ready, stopping"
  exit 0
fi

cd /app
rm -f tmp/pids/server.pid
echo "[icestore] migrating the database"
/app/docker-entrypoint.sh ./bin/rails db:migrate
exec /app/docker-entrypoint.sh "$@"
