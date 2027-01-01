#!/bin/bash
# readflow all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7833}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/auth" "$DATA/cache"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASSWORD 16
ensure_secret HASH_KEY 32
ensure_secret HASH_SALT 32
DB_PASSWORD=$(secret DB_PASSWORD)
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
HASH_KEY=$(secret HASH_KEY)
HASH_SALT=$(secret HASH_SALT)

mkdir -p "$DATA/cache" "$DATA/auth"
# Sign-in is the browser's own password box, checked against this file.
if [ ! -s "$DATA/auth/htpasswd" ]; then
  htpasswd -nbB admin "$ADMIN_PASSWORD" > "$DATA/auth/htpasswd"
  log "made the htpasswd file with the user admin"
fi
chmod 644 "$DATA/auth/htpasswd"
READFLOW_AUTHN_ADMINS=${READFLOW_AUTHN_ADMINS:-admin}
HASH_KEY_HEX=$(printf '%s' "$HASH_KEY" | od -An -tx1 | tr -d ' \n')
HASH_SALT_HEX=$(printf '%s' "$HASH_SALT" | od -An -tx1 | tr -d ' \n')

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = readflow ]; then
    mkdir -p "$d/config"
    mountpoint -q "$d/config" || mount --bind "$DATA/auth" "$d/config" 2>/dev/null \
      || log "WARNING: could not bind $DATA/auth to $d/config"
    mkdir -p "$d/cache"
    mountpoint -q "$d/cache" || mount --bind "$DATA/cache" "$d/cache" 2>/dev/null \
      || log "WARNING: could not bind $DATA/cache to $d/cache"
  fi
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

mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

write_env readflow "$TZV" \
  "READFLOW_CONFIG=/etc/readflow.toml" \
  "READFLOW_UI_DIRECTORY=/var/local/html" \
  "READFLOW_DATABASE_URI=postgres://readflow:${DB_PASSWORD}@127.0.0.1/readflow?sslmode=disable" \
  "READFLOW_HTTP_LISTEN_ADDR=127.0.0.1:8081" \
  "READFLOW_HTTP_PUBLIC_URL=${PUBLIC_URL}" \
  "READFLOW_UI_PUBLIC_URL=${PUBLIC_URL}" \
  "READFLOW_AUTHN_METHOD=basic" \
  "READFLOW_AUTHN_ADMINS=${READFLOW_AUTHN_ADMINS}" \
  "READFLOW_AUTHN_BASIC_HTPASSWD_FILE=file:///config/htpasswd" \
  "READFLOW_HASH_SECRET_KEY=${HASH_KEY_HEX}" \
  "READFLOW_HASH_SECRET_SALT=${HASH_SALT_HEX}" \
  "READFLOW_IMAGE_CACHE=boltdb:///cache/images.cache?maxSize=256,maxEntries=5000,maxEntrySize=1" \
  "REAFLOW_LOG_FORMAT=text"
pass_env readflow 'READFLOW_LOG_LEVEL|READFLOW_AVATAR_SERVICE_PROVIDER|READFLOW_SRAPING_BLOCK_LIST|READFLOW_PDF_SERVICE_PROVIDER|READFLOW_IMAGE_PROXY_URL'

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "User" "admin"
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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='readflow'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE readflow LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE readflow PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='readflow'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE readflow OWNER readflow;"
pg_stop_local


log "starting PostgreSQL, readflow and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
