#!/bin/bash
# LibrePhotos all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7830}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/protected_media" "$DATA/logs" "$DATA/cache" "$DATA/../photos"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret SECRET_KEY 48
ensure_secret ADMIN_PASSWORD 12
DB_PASSWORD=$(secret DB_PASSWORD)
SECRET_KEY=$(secret SECRET_KEY)
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)

mkdir -p "$DATA/protected_media" "$DATA/logs" "$DATA/cache"
ADMIN_USERNAME=${ADMIN_USERNAME:-admin}
ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = backend ]; then
    mkdir -p "$d/protected_media"
    mountpoint -q "$d/protected_media" || mount --bind "$DATA/protected_media" "$d/protected_media" 2>/dev/null \
      || log "WARNING: could not bind $DATA/protected_media to $d/protected_media"
    mkdir -p "$d/logs"
    mountpoint -q "$d/logs" || mount --bind "$DATA/logs" "$d/logs" 2>/dev/null \
      || log "WARNING: could not bind $DATA/logs to $d/logs"
    mkdir -p "$d/root/.cache"
    mountpoint -q "$d/root/.cache" || mount --bind "$DATA/cache" "$d/root/.cache" 2>/dev/null \
      || log "WARNING: could not bind $DATA/cache to $d/root/.cache"
    mkdir -p "$d/data"
    mountpoint -q "$d/data" || mount --bind "$DATA/../photos" "$d/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/../photos to $d/data"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 8001 8002 8003 8005 8006 8007 8008 8010 8011 5432 6379 "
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

write_env backend "$TZV" \
  "SECRET_KEY=${SECRET_KEY}" \
  "BACKEND_HOST=127.0.0.1" \
  "ADMIN_EMAIL=${ADMIN_EMAIL}" \
  "ADMIN_USERNAME=${ADMIN_USERNAME}" \
  "ADMIN_PASSWORD=${ADMIN_PASSWORD}" \
  "DB_BACKEND=postgresql" \
  "DB_NAME=librephotos" \
  "DB_USER=librephotos" \
  "DB_PASS=${DB_PASSWORD}" \
  "DB_HOST=127.0.0.1" \
  "DB_PORT=5432" \
  "CSRF_TRUSTED_ORIGINS=${PUBLIC_URL}" \
  "DEBUG=0"
pass_env backend 'ALLOW_UPLOAD|SKIP_PATTERNS|MAPBOX_API_KEY|WEB_CONCURRENCY'

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "User" "$ADMIN_USERNAME"
cred_add "Password" "$ADMIN_PASSWORD"

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

pg_setup /usr/lib/postgresql/17/bin
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
fi
pg_start_local
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='librephotos'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE librephotos LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE librephotos PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='librephotos'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE librephotos OWNER librephotos;"
pg_stop_local


log "starting PostgreSQL, backend and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
