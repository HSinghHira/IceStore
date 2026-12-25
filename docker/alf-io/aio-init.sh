#!/bin/bash
# alf.io all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7799}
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
ensure_secret ADMIN_PASS 12
DB_PASSWORD=$(secret DB_PASSWORD)
ADMIN_PASS=$(secret ADMIN_PASS)

ADMIN_PASSWORD_V=${ADMIN_PASSWORD:-$ADMIN_PASS}
# The one-time admin password job reads this file; it is removed once the
# password is set, and never written again after that.
if [ ! -f "$STATE/admin-password-set" ]; then
  mkdir -p "$RUN"; (umask 077; printf '%s' "$ADMIN_PASSWORD_V" > "$RUN/admin-password")
fi

chroot_extra() {
  local d=$1 name=$2 own
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 8081 5432 6379 "
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != "$GATEWAY_PORT" ]; then
  case "$INTERNAL_PORTS" in
    *" $PUBLIC_PORT "*) ;;
    *) EXTRA_LISTEN="listen $PUBLIC_PORT;" ;;
  esac
fi
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" "$NGINX_TPL" > "$NGINX_OUT"
# The app insists on https (it redirects every plain request). Over a
# plain http PUBLIC_URL the gateway tells it the request was https,
# turns its https redirects back into http and takes the Secure flag
# off its cookies; with an https PUBLIC_URL those lines are dropped.
case $PUBLIC_URL in
  https://*) sed -i -e "/HTTP-ONLY-LINE/d" -e "s/ *# HTTPS-ONLY-LINE//" "$NGINX_OUT" ;;
  *) sed -i -e "/HTTPS-ONLY-LINE/d" -e "s/ *# HTTP-ONLY-LINE//" "$NGINX_OUT" ;;
esac

mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

write_env alfio "$TZV" \
  "POSTGRES_PORT_5432_TCP_PORT=5432" \
  "POSTGRES_PORT_5432_TCP_ADDR=127.0.0.1" \
  "POSTGRES_ENV_POSTGRES_DB=alfio" \
  "POSTGRES_ENV_POSTGRES_USERNAME=alfio" \
  "POSTGRES_ENV_POSTGRES_PASSWORD=${DB_PASSWORD}" \
  "SPRING_PROFILES_ACTIVE=jdbc-session" \
  "SERVER_PORT=8081" \
  "SERVER_FORWARD_HEADERS_STRATEGY=native"
pass_env alfio 'ALFIO_JAVA_OPTS'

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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='alfio'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE alfio LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE alfio PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='alfio'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE alfio OWNER alfio;"
pg_psql -d alfio -c 'CREATE EXTENSION IF NOT EXISTS "pgcrypto";'
pg_stop_local

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "User" "admin"
cred_add "Password" "$ADMIN_PASSWORD_V"
cred_note "Sign in at /admin. If you changed the password in alf.io, use that one."

log "starting PostgreSQL, alfio and the gateway"
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
