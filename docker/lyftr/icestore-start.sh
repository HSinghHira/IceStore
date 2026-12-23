#!/bin/sh
# IceStore start script for Lyftr.
#
#   - /data/secrets.env: JWT_SECRET, made on first start (upstream refuses
#     to start without one).
#   - Starts the Lyftr API (upstream's backend container) on 127.0.0.1:3000,
#     then nginx in the foreground through upstream's own entrypoint. If
#     either stops, the container stops, so Docker's restart policy brings
#     both back together.
set -eu

mkdir -p /data
SECRETS=/data/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"
if ! grep -q '^JWT_SECRET=' "$SECRETS"; then
  echo "JWT_SECRET=$(openssl rand -hex 32)" >> "$SECRETS"
  echo "[icestore] first start: made JWT_SECRET"
fi
if [ -z "${JWT_SECRET:-}" ]; then
  JWT_SECRET=$(sed -n 's/^JWT_SECRET=//p' "$SECRETS")
fi
export JWT_SECRET

# Your settings: blank means Lyftr's default.
for v in INVITE_CODE TERMS_URL PRIVACY_URL OEDB_CATALOG_URLS CORS_ORIGIN; do
  eval "val=\${$v:-}"
  [ -n "$val" ] || unset "$v"
done
export REGISTRATION="${REGISTRATION:-first-user}"
export DEMO_MODE="${DEMO_MODE:-false}"

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  echo "[icestore] dry run: secrets ready, stopping"
  exit 0
fi

(cd /data && exec lyftr-api) &
api_pid=$!

/docker-entrypoint.sh "$@" &
web_pid=$!

trap 'kill "$api_pid" "$web_pid" 2>/dev/null' TERM INT

# Stop when either one stops.
while kill -0 "$api_pid" 2>/dev/null && kill -0 "$web_pid" 2>/dev/null; do
  sleep 2
done
kill "$api_pid" "$web_pid" 2>/dev/null || true
wait "$web_pid" 2>/dev/null || exit 1
