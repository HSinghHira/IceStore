#!/bin/bash
# Budget Board all-in-one: makes secrets, writes each service's environment,
# prepares the database, then hands over to supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
GATEWAY_PORT=8080

. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# Blank settings (ZimaOS passes them as empty strings) keep the defaults.
for name in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$name"
done

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7795}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)

DISABLE_NEW_USERS_V=${DISABLE_NEW_USERS:-false}

chroot_extra() {
  local d=$1 name=$2 own
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 5000 6253 5432 6379 "
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != "$GATEWAY_PORT" ]; then
  case "$INTERNAL_PORTS" in
    *" $PUBLIC_PORT "*) ;;
    *) EXTRA_LISTEN="listen $PUBLIC_PORT;" ;;
  esac
fi
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" "$NGINX_TPL" > "$NGINX_OUT"

mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

write_env server "$TZV" \
  "ASPNETCORE_HTTP_PORTS=5000" \
  "CLIENT_ADDRESS=127.0.0.1" \
  "POSTGRES_HOST=127.0.0.1" \
  "POSTGRES_PORT=5432" \
  "POSTGRES_DATABASE=budgetboard" \
  "POSTGRES_USER=budgetboard" \
  "POSTGRES_PASSWORD=${DB_PASSWORD}" \
  "Logging__LogLevel__Default=${LOG_LEVEL:-Information}" \
  "AUTO_UPDATE_DB=true" \
  "DISABLE_NEW_USERS=${DISABLE_NEW_USERS_V}" \
  "ALLOWED_OUTBOUND_TARGETS=${ALLOWED_OUTBOUND_TARGETS:-bridge.simplefin.org,beta-bridge.simplefin.org}"
pass_env server 'OIDC_[A-Z_]+|EMAIL_[A-Z_]+|DISABLE_LOCAL_AUTH|DISABLE_UPDATE_CHECK|DISABLE_AUTO_SYNC|SYNC_INTERVAL_HOURS'

write_env client "$TZV" \
  "PORT=6253" \
  "VITE_SERVER_ADDRESS=127.0.0.1" \
  "VITE_OIDC_ENABLED=${OIDC_ENABLED:-false}" \
  "VITE_OIDC_PROVIDER=${OIDC_ISSUER:-}" \
  "VITE_OIDC_CLIENT_ID=${OIDC_CLIENT_ID:-}" \
  "VITE_DISABLE_NEW_USERS=${DISABLE_NEW_USERS_V}" \
  "VITE_DISABLE_LOCAL_AUTH=${DISABLE_LOCAL_AUTH:-false}"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

pg_setup /usr/lib/postgresql/16/bin
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
fi
pg_start_local
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='budgetboard'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE budgetboard LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE budgetboard PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='budgetboard'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE budgetboard OWNER budgetboard;"
pg_stop_local

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Make your account on the first visit."

log "starting PostgreSQL, server, client and the gateway"
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
