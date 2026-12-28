#!/bin/bash
# IceStore start script for Hatchet Lite. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on first start.
#   - ADMIN_PASSWORD: blank means the one in /data/.admin_password, made on
#     first start. Hatchet only uses it to make the first admin user; change
#     it later in the dashboard.
#   - SERVER_URL: the address browsers use. While it still has
#     [ZIMAOS-IP-ADDRESS], localhost is used and the log says what to do.
#     The cookie domain and the gRPC address workers get come from it.
#   - Every other blank variable is dropped, so Hatchet uses its default.
#   - first start: initdb and the hatchet database and role.
#
# Then supervisord runs PostgreSQL and Hatchet (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PASS_FILE=$DATA/.admin_password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/config"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
DATABASE_URL="postgresql://hatchet:${DB_PASSWORD}@127.0.0.1:5432/hatchet?sslmode=disable"
export DB_PASSWORD DATABASE_URL

# ---- first admin ----
[ -n "${ADMIN_EMAIL:-}" ] || ADMIN_EMAIL=admin@example.com
[ -n "${ADMIN_NAME:-}" ] || ADMIN_NAME=Admin
PASSWORD_SET=
if [ -n "${ADMIN_PASSWORD:-}" ]; then
  PASSWORD_SET=1
elif [ -s "$PASS_FILE" ]; then
  ADMIN_PASSWORD=$(cat "$PASS_FILE")
else
  # Hatchet wants upper and lower case letters and a digit.
  printf 'Ice%sA1' "$(openssl rand -hex 8)" > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  ADMIN_PASSWORD=$(cat "$PASS_FILE")
  log "first start: made the admin password in /data/.admin_password."
fi
export ADMIN_EMAIL ADMIN_NAME ADMIN_PASSWORD

# ---- SERVER_URL and what follows from it ----
SERVER_URL=${SERVER_URL:-http://[ZIMAOS-IP-ADDRESS]:8427}
case $SERVER_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "SERVER_URL is still $SERVER_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:8427. Until then Hatchet only works at http://localhost:8427."
    SERVER_URL=${SERVER_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
host=${SERVER_URL#*://}
host=${host%%/*}
host_only=${host%%:*}
[ -n "${SERVER_AUTH_COOKIE_DOMAIN:-}" ] || SERVER_AUTH_COOKIE_DOMAIN=$host_only
case $SERVER_URL in
  https://*) : "${SERVER_AUTH_COOKIE_INSECURE:=f}" ;;
  *) [ -n "${SERVER_AUTH_COOKIE_INSECURE:-}" ] || SERVER_AUTH_COOKIE_INSECURE=t ;;
esac
[ -n "${SERVER_GRPC_PORT:-}" ] || SERVER_GRPC_PORT=8428
[ -n "${SERVER_GRPC_BROADCAST_ADDRESS:-}" ] || SERVER_GRPC_BROADCAST_ADDRESS="$host_only:$SERVER_GRPC_PORT"
[ -n "${SERVER_GRPC_BIND_ADDRESS:-}" ] || SERVER_GRPC_BIND_ADDRESS=0.0.0.0
[ -n "${SERVER_GRPC_INSECURE:-}" ] || SERVER_GRPC_INSECURE=t
[ -n "${SERVER_AUTH_SET_EMAIL_VERIFIED:-}" ] || SERVER_AUTH_SET_EMAIL_VERIFIED=t
SERVER_INTERNAL_CLIENT_INTERNAL_GRPC_BROADCAST_ADDRESS="127.0.0.1:$SERVER_GRPC_PORT"
export SERVER_URL SERVER_AUTH_COOKIE_DOMAIN SERVER_AUTH_COOKIE_INSECURE SERVER_GRPC_PORT \
  SERVER_GRPC_BROADCAST_ADDRESS SERVER_GRPC_BIND_ADDRESS SERVER_GRPC_INSECURE \
  SERVER_AUTH_SET_EMAIL_VERIFIED SERVER_INTERNAL_CLIENT_INTERNAL_GRPC_BROADCAST_ADDRESS

# ---- every other blank variable: Hatchet's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# Hatchet's quickstart writes its keys to ./config (the image works in /).
if [ ! -L /config ]; then
  rm -rf /config
  ln -s "$DATA/config" /config
fi

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql16 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE hatchet LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE hatchet OWNER hatchet;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "$SERVER_URL")"
cred_add EMAIL "$ADMIN_EMAIL"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_add GRPC_ADDRESS "$SERVER_GRPC_BROADCAST_ADDRESS"
if [ -z "$PASSWORD_SET" ]; then
  cred_note "Also saved in /DATA/AppData/hatchet/data/.admin_password"
fi
cred_note "The password is used for the first admin only; change it in the dashboard."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
