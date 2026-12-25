#!/bin/bash
# Open Archiver all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7812}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7812, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/redis" "$DATA/meili" "$DATA/archive"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret MEILI_KEY 24
ensure_secret JWT_SECRET 32
ensure_secret ENCRYPTION_KEY 32
ensure_secret STORAGE_ENCRYPTION_KEY 32
DB_PASSWORD=$(secret DB_PASSWORD)
MEILI_KEY=$(secret MEILI_KEY)
JWT_SECRET=$(secret JWT_SECRET)
ENCRYPTION_KEY=$(secret ENCRYPTION_KEY)
STORAGE_ENCRYPTION_KEY=$(secret STORAGE_ENCRYPTION_KEY)

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = meilisearch ]; then
    mkdir -p "$d/meili_data"
    mountpoint -q "$d/meili_data" || mount --bind "$DATA/meili" "$d/meili_data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/meili to $d/meili_data"
  fi
  if [ "$name" = app ]; then
    mkdir -p "$d/var/data/open-archiver"
    mountpoint -q "$d/var/data/open-archiver" || mount --bind "$DATA/archive" "$d/var/data/open-archiver" 2>/dev/null \
      || log "WARNING: could not bind $DATA/archive to $d/var/data/open-archiver"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3000 4000 5432 6379 7700 5432 6379 "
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

write_env meilisearch "$TZV" \
  "MEILI_MASTER_KEY=${MEILI_KEY}" \
  "MEILI_ENV=production" \
  "MEILI_NO_ANALYTICS=true" \
  "MEILI_HTTP_ADDR=127.0.0.1:7700" \
  "MEILI_EXPERIMENTAL_DUMPLESS_UPGRADE=true"

write_env app "$TZV" \
  "NODE_ENV=production" \
  "HOST=127.0.0.1" \
  "PORT_BACKEND=4000" \
  "PORT_FRONTEND=3000" \
  "APP_URL=${PUBLIC_URL}" \
  "ORIGIN=${PUBLIC_URL}" \
  "DATABASE_URL=postgresql://open_archive:${DB_PASSWORD}@127.0.0.1:5432/open_archive" \
  "MEILI_MASTER_KEY=${MEILI_KEY}" \
  "MEILI_HOST=http://127.0.0.1:7700" \
  "REDIS_HOST=127.0.0.1" \
  "REDIS_PORT=6379" \
  "REDIS_PASSWORD=" \
  "REDIS_TLS_ENABLED=false" \
  "STORAGE_LOCAL_ROOT_PATH=/var/data/open-archiver" \
  "STORAGE_TYPE=${STORAGE_TYPE:-local}" \
  "JWT_SECRET=${JWT_SECRET}" \
  "JWT_EXPIRES_IN=${JWT_EXPIRES_IN:-7d}" \
  "ENCRYPTION_KEY=${ENCRYPTION_KEY}" \
  "STORAGE_ENCRYPTION_KEY=${STORAGE_ENCRYPTION_KEY}" \
  "BODY_SIZE_LIMIT=${BODY_SIZE_LIMIT:-100M}" \
  "TIKA_URL=${TIKA_URL:-}"
pass_env app 'SYNC_FREQUENCY|ALL_INCLUSIVE_ARCHIVE|ARCHIVE_DRAFTS|ENABLE_DELETION|INGESTION_[A-Z_]+|INDEXING_[A-Z_]+|STORAGE_S3_[A-Z_]+|MEILI_INDEXING_[A-Z]+|RATE_LIMIT_[A-Z_]+'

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

pg_setup /usr/lib/postgresql/17/bin
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
fi
pg_start_local
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='open_archive'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE open_archive LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE open_archive PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='open_archive'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE open_archive OWNER open_archive;"
pg_stop_local

chown redis:redis "$DATA/redis"

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Make the admin account on the first visit."

log "starting PostgreSQL, Redis, meilisearch, app and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
