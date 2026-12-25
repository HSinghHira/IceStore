#!/bin/bash
# bitmagnet all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7814}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/bm-config" "$DATA/bm-data"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = bitmagnet ]; then
    mkdir -p "$d/root/.config/bitmagnet"
    mountpoint -q "$d/root/.config/bitmagnet" || mount --bind "$DATA/bm-config" "$d/root/.config/bitmagnet" 2>/dev/null \
      || log "WARNING: could not bind $DATA/bm-config to $d/root/.config/bitmagnet"
    mkdir -p "$d/root/.local/share/bitmagnet"
    mountpoint -q "$d/root/.local/share/bitmagnet" || mount --bind "$DATA/bm-data" "$d/root/.local/share/bitmagnet" 2>/dev/null \
      || log "WARNING: could not bind $DATA/bm-data to $d/root/.local/share/bitmagnet"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3333 5432 7815 5432 6379 "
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

write_env bitmagnet "$TZV" \
  "HOME=/root" \
  "POSTGRES_HOST=127.0.0.1" \
  "POSTGRES_USER=bitmagnet" \
  "POSTGRES_PASSWORD=${DB_PASSWORD}" \
  "POSTGRES_NAME=bitmagnet" \
  "HTTP_SERVER_PORT=127.0.0.1:3333" \
  "DHT_SERVER_PORT=7815"
pass_env bitmagnet 'TMDB_API_KEY|TMDB_ENABLED|DHT_CRAWLER_SCALING_FACTOR|LOG_LEVEL'
printf '%s\n' '/usr/local/bin/bitmagnet' 'worker' 'run' '--all' > "$RUN/bitmagnet.argv"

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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='bitmagnet'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE bitmagnet LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE bitmagnet PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='bitmagnet'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE bitmagnet OWNER bitmagnet;"
pg_stop_local

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"

log "starting PostgreSQL, bitmagnet and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
