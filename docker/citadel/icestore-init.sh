#!/bin/bash
# IceStore start script for Citadel. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on first start.
#   - /app/data (Citadel's own files) is kept in /data/app.
#   - CITADEL_PUBLIC_URL comes from PUBLIC_URL. Citadel only accepts sign-ins
#     from the browser address it names. While it still has
#     [ZIMAOS-IP-ADDRESS], localhost is used and the log says what to do.
#   - Every other blank variable is dropped, so Citadel uses its default.
#   - first start: initdb and the citadel database and role.
#
# Then supervisord runs PostgreSQL and Citadel (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PORT=7482
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/app"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret PG_PASSWORD 24
PG_PASSWORD=$(secret PG_PASSWORD)
export PG_PASSWORD PG_HOST=127.0.0.1 PG_PORT=5432 PG_USER=citadel PG_DATABASE=citadel

# ---- address ----
PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:$PORT}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:$PORT. Until then Citadel only signs you in at http://localhost:$PORT."
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
PUBLIC_URL=${PUBLIC_URL%/}
export CITADEL_PUBLIC_URL=$PUBLIC_URL
export CITADEL_HTTP_LISTEN_PORT=8000 CITADEL_EDGE_GRPC_LISTEN_PORT=8001
[ -n "${CITADEL_TRANSPORT_MODE:-}" ] || export CITADEL_TRANSPORT_MODE=Disabled

# ---- every other blank variable: Citadel's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# Citadel runs as uid 65532 and keeps its files in /app/data.
if [ ! -L /app/data ]; then
  rm -rf /app/data
  ln -s "$DATA/app" /app/data
fi
chown -R 65532:0 "$DATA/app"

# ---- PostgreSQL 19 (in /opt/pg with its own libraries) ----
export LD_LIBRARY_PATH=/opt/pg/usr/local/lib:/opt/pg/usr/lib:/opt/pg/lib
pg_setup /opt/pg/usr/local/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  PG_PASSWORD=$(openssl rand -hex 24) pg_initdb --data-checksums   # superuser; socket only
  pg_start_local
  pg_psql -c "CREATE ROLE citadel LOGIN PASSWORD '$(secret PG_PASSWORD)';" \
          -c "CREATE DATABASE citadel OWNER citadel;"
  pg_stop_local
fi
unset LD_LIBRARY_PATH

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Open it and create the first administrator account. Do this soon: until then, anyone who can open the page can."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
