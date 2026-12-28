#!/bin/bash
# IceStore start script for ShellHub. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on the first start.
#   - /data/keys: the API key pair (signs sign-in tokens) and the SSH host
#     key, made with openssl on the first start, as upstream's keygen does.
#   - /data also holds the gateway's (Caddy's) files, as upstream's
#     gateway_data volume.
#   - Every other blank variable is dropped, so the app uses its default.
#   - first start: initdb and the shellhub database and role.
#
# Then supervisord runs PostgreSQL and ShellHub (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
DATABASE_URL="postgresql://shellhub:${DB_PASSWORD}@127.0.0.1:5432/shellhub"
export DB_PASSWORD DATABASE_URL

mkdir -p "$DATA/keys"
if [ ! -s "$DATA/keys/api_private_key" ]; then
  log "first start: making the API keys and the SSH host key"
  openssl genpkey -algorithm RSA -out "$DATA/keys/api_private_key" -pkeyopt rsa_keygen_bits:2048 2>/dev/null
  openssl pkey -in "$DATA/keys/api_private_key" -out "$DATA/keys/api_public_key" -pubout
  openssl genpkey -algorithm RSA -out "$DATA/keys/ssh_private_key" -pkeyopt rsa_keygen_bits:2048 2>/dev/null
fi
PRIVATE_KEY=$DATA/keys/api_private_key
PUBLIC_KEY=$DATA/keys/api_public_key
SSH_HOST_KEY_FILE=$DATA/keys/ssh_private_key
POSTGRES_HOST=127.0.0.1
POSTGRES_PORT=5432
POSTGRES_USERNAME=shellhub
POSTGRES_PASSWORD=$DB_PASSWORD
POSTGRES_DATABASE=shellhub
case "${SHELLHUB_DOMAIN:-}" in
  ""|*"["*) log "SHELLHUB_DOMAIN still says [ZIMAOS-IP-ADDRESS]: set it to your ZimaOS IP address in the app settings"
         SHELLHUB_DOMAIN=localhost ;;
esac
[ -n "${SHELLHUB_GATEWAY:-}" ] || SHELLHUB_GATEWAY=true
[ -n "${SHELLHUB_SSH_PORT:-}" ] || SHELLHUB_SSH_PORT=8485
[ -n "${SHELLHUB_EDITION:-}" ] || SHELLHUB_EDITION=community
[ -n "${SHELLHUB_TELEMETRY:-}" ] || SHELLHUB_TELEMETRY=false
[ -n "${SHELLHUB_LOG_LEVEL:-}" ] || SHELLHUB_LOG_LEVEL=info
SHELLHUB_VERSION=v0.33.0
export PRIVATE_KEY PUBLIC_KEY SSH_HOST_KEY_FILE POSTGRES_HOST POSTGRES_PORT POSTGRES_USERNAME POSTGRES_PASSWORD POSTGRES_DATABASE SHELLHUB_DOMAIN SHELLHUB_GATEWAY SHELLHUB_SSH_PORT SHELLHUB_EDITION SHELLHUB_TELEMETRY SHELLHUB_LOG_LEVEL SHELLHUB_VERSION

# ---- every other blank variable: the app's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022


# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql18 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE shellhub LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE shellhub OWNER shellhub;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:8484/setup"
cred_note "Open /setup to create the admin account and its namespace."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
