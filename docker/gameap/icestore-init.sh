#!/bin/bash
# IceStore start script for GameAP. Runs as root, once per start:
#
#   - /data/secrets.env: ENCRYPTION_KEY and AUTH_SECRET (upstream refuses to
#     start without them), the database password and the first admin
#     password, made on first start.
#   - first start: initdb and the gameap database and role.
#
# Then supervisord runs PostgreSQL, Redis and GameAP (svc.sh). GameAP makes
# the admin user itself on its first start, with ADMIN_PASSWORD from here.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/redis" "$DATA/files"
umask 077
touch "$SECRETS"
ensure_secret DB_PASS 24
ensure_b64 ENC_KEY 32
ensure_b64 AUTH_KEY 32
ensure_secret ADMIN_PASS 12
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
POSTGRES_PASSWORD=$(secret DB_PASS)
# Upstream's format: base64: and 32 random bytes.
ENCRYPTION_KEY=base64:$(secret ENC_KEY)
AUTH_SECRET=base64:$(secret AUTH_KEY)
export POSTGRES_PASSWORD ENCRYPTION_KEY AUTH_SECRET
export DATABASE_URL="postgres://gameap:${POSTGRES_PASSWORD}@127.0.0.1:5432/gameap?sslmode=disable"
umask 022

# ---- your settings: blank means GameAP's default ----
for v in LOGGER_LEVEL RBAC_CACHE_TTL FILES_S3_ENDPOINT FILES_S3_ACCESS_KEY_ID \
         FILES_S3_SECRET_ACCESS_KEY FILES_S3_BUCKET FILES_S3_REGION; do
  [ -n "${!v:-}" ] || unset "$v"
done
export ADMIN_LOGIN=${ADMIN_LOGIN:-admin}
export ADMIN_EMAIL=${ADMIN_EMAIL:-admin@localhost}
PASSWORD_SET=${ADMIN_PASSWORD:-}
export ADMIN_PASSWORD=${ADMIN_PASSWORD:-$(secret ADMIN_PASS)}
[ -n "${FILES_DRIVER:-}" ] || export FILES_DRIVER=local
# GameAP Daemon on your game machines connects to the node port, which
# ZimaOS publishes as 7424. GRPC_EXTERNAL_HOST (your ZimaOS IP) also goes
# into the panel's TLS certificate.
export GRPC_EXTERNAL_PORT=${GRPC_EXTERNAL_PORT:-7424}
[ -n "${GRPC_EXTERNAL_HOST:-}" ] || unset GRPC_EXTERNAL_HOST

# GameAP stops when its file folder is missing.
mkdir -p "$DATA/files/transfers"
chown -R gameap:gameap "$DATA/files"

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE gameap LOGIN PASSWORD '${POSTGRES_PASSWORD}';" \
          -c "CREATE DATABASE gameap OWNER gameap;"
  pg_stop_local
fi
chown -R redis:redis "$DATA/redis"

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7423"
cred_add USER "$ADMIN_LOGIN"
cred_add PASSWORD "$ADMIN_PASSWORD"
[ -n "$PASSWORD_SET" ] || cred_note "Also saved in /DATA/AppData/gameap/data/secrets.env (ADMIN_PASS)"
cred_note "Only used for the first admin. Change it in your profile after you sign in."

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
