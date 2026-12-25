#!/bin/bash
# Zammad all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7811}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/redis" "$DATA/zammad-storage"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = rails ]; then
    mkdir -p "$d/opt/zammad/storage"
    mountpoint -q "$d/opt/zammad/storage" || mount --bind "$DATA/zammad-storage" "$d/opt/zammad/storage" 2>/dev/null \
      || log "WARNING: could not bind $DATA/zammad-storage to $d/opt/zammad/storage"
    own=$(awk -F: -v u='1000' '$1==u||$3==u{print $3":"$4; exit}' "$d/etc/passwd" 2>/dev/null || true)
    [ -n "$own" ] && chown -R "$own" "$DATA/zammad-storage" 2>/dev/null || true
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3000 6042 5432 6379 11211 5432 6379 "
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

write_env rails "$TZV" \
  "HOME=/opt/zammad" \
  "POSTGRESQL_DB=zammad" \
  "POSTGRESQL_HOST=127.0.0.1" \
  "POSTGRESQL_USER=zammad" \
  "POSTGRESQL_PASS=${DB_PASSWORD}" \
  "POSTGRESQL_PORT=5432" \
  "POSTGRESQL_OPTIONS=?pool=50" \
  "POSTGRESQL_DB_CREATE=false" \
  "REDIS_URL=redis://127.0.0.1:6379" \
  "MEMCACHE_SERVERS=127.0.0.1:11211" \
  "ELASTICSEARCH_ENABLED=${ELASTICSEARCH_ENABLED:-false}" \
  "ZAMMAD_RAILSSERVER_HOST=127.0.0.1" \
  "ZAMMAD_WEBSOCKET_HOST=127.0.0.1" \
  "RAILS_TRUSTED_PROXIES=127.0.0.1,::1"
pass_env rails 'ELASTICSEARCH_(HOST|PORT|SCHEMA|USER|PASS|NAMESPACE|REINDEX)|ZAMMAD_WEB_CONCURRENCY|ZAMMAD_SESSION_JOBS_CONCURRENT|ZAMMAD_SAFE_MODE'
printf '%s\n' '/bin/bash' '-c' '/opt/zammad/bin/docker-entrypoint zammad-init && exec bundle exec puma -b tcp://127.0.0.1:3000 -e production' > "$RUN/rails.argv"

write_env scheduler "$TZV" \
  "HOME=/opt/zammad" \
  "POSTGRESQL_DB=zammad" \
  "POSTGRESQL_HOST=127.0.0.1" \
  "POSTGRESQL_USER=zammad" \
  "POSTGRESQL_PASS=${DB_PASSWORD}" \
  "POSTGRESQL_PORT=5432" \
  "POSTGRESQL_OPTIONS=?pool=50" \
  "POSTGRESQL_DB_CREATE=false" \
  "REDIS_URL=redis://127.0.0.1:6379" \
  "MEMCACHE_SERVERS=127.0.0.1:11211" \
  "ELASTICSEARCH_ENABLED=${ELASTICSEARCH_ENABLED:-false}" \
  "ZAMMAD_RAILSSERVER_HOST=127.0.0.1" \
  "ZAMMAD_WEBSOCKET_HOST=127.0.0.1" \
  "RAILS_TRUSTED_PROXIES=127.0.0.1,::1"
pass_env scheduler 'ELASTICSEARCH_(HOST|PORT|SCHEMA|USER|PASS|NAMESPACE|REINDEX)|ZAMMAD_SAFE_MODE'
echo rails > "$RUN/scheduler.rootfs"
printf '%s\n' '/opt/zammad/bin/docker-entrypoint' 'zammad-scheduler' > "$RUN/scheduler.argv"

write_env websocket "$TZV" \
  "HOME=/opt/zammad" \
  "POSTGRESQL_DB=zammad" \
  "POSTGRESQL_HOST=127.0.0.1" \
  "POSTGRESQL_USER=zammad" \
  "POSTGRESQL_PASS=${DB_PASSWORD}" \
  "POSTGRESQL_PORT=5432" \
  "POSTGRESQL_OPTIONS=?pool=50" \
  "POSTGRESQL_DB_CREATE=false" \
  "REDIS_URL=redis://127.0.0.1:6379" \
  "MEMCACHE_SERVERS=127.0.0.1:11211" \
  "ELASTICSEARCH_ENABLED=${ELASTICSEARCH_ENABLED:-false}" \
  "ZAMMAD_RAILSSERVER_HOST=127.0.0.1" \
  "ZAMMAD_WEBSOCKET_HOST=127.0.0.1" \
  "RAILS_TRUSTED_PROXIES=127.0.0.1,::1"
echo rails > "$RUN/websocket.rootfs"
printf '%s\n' '/opt/zammad/bin/docker-entrypoint' 'zammad-websocket' > "$RUN/websocket.argv"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Open the app and make your admin account in the setup wizard."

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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='zammad'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE zammad LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE zammad PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='zammad'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE zammad OWNER zammad;"
pg_stop_local

chown redis:redis "$DATA/redis"

log "starting PostgreSQL, Redis, rails, scheduler, websocket and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
