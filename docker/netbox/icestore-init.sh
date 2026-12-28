#!/bin/bash
# IceStore start script for NetBox (the image's entrypoint; runs as root,
# then hands over to linuxserver's /init). NetBox needs PostgreSQL and Redis;
# this image runs both inside the container (s6 services svc-postgres and
# svc-redis, see the Dockerfile), so it is one app with one folder.
#
#   - The database password (inside the container only) is made on first
#     start and kept in /config/.icestore-secrets.env.
#   - SUPERUSER_PASSWORD: set in the app settings wins; blank means the one
#     made on first start. NetBox only uses it when it makes the admin user.
#   - ALLOWED_HOST: blank means * (answer to any address).
#   - prints the login in a CREDENTIALS box once NetBox answers.
set -euo pipefail

SECRETS=/config/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /config
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret SUPERUSER_PASSWORD 10
[ -n "${SUPERUSER_PASSWORD:-}" ] || SUPERUSER_PASSWORD=$(secret SUPERUSER_PASSWORD)
umask 022

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

export DB_HOST=127.0.0.1 DB_PORT=5432 DB_NAME=netbox DB_USER=netbox
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD
export REDIS_HOST=127.0.0.1 REDIS_PORT=6379
export SUPERUSER_EMAIL="${SUPERUSER_EMAIL:-admin@example.com}"
export SUPERUSER_PASSWORD
export ALLOWED_HOST="${ALLOWED_HOST:-*}"

cred_reset
cred_add URL "http://<your ZimaOS IP>:8536"
cred_add USERNAME admin
cred_add PASSWORD "$SUPERUSER_PASSWORD"
cred_note "Set when NetBox makes the admin user on first start; change it in NetBox after."
cred_note "Also saved in /DATA/AppData/netbox/config/.icestore-secrets.env"
CRED_WAIT_SECONDS=900 /usr/local/lib/icestore/credentials.sh http://127.0.0.1:8000/login/ &

exec /init "$@"
