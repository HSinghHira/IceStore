#!/bin/bash
# Chartbrew all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7816}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/redis" "$DATA/uploads"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret CB_SECRET 32
ensure_secret CB_ENCRYPTION_KEY 32
DB_PASSWORD=$(secret DB_PASSWORD)
CB_SECRET=$(secret CB_SECRET)
CB_ENCRYPTION_KEY=$(secret CB_ENCRYPTION_KEY)

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = app ]; then
    mkdir -p "$d/code/server/uploads"
    mountpoint -q "$d/code/server/uploads" || mount --bind "$DATA/uploads" "$d/code/server/uploads" 2>/dev/null \
      || log "WARNING: could not bind $DATA/uploads to $d/code/server/uploads"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 4019 5432 6379 5432 6379 "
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

write_env app "$TZV" \
  "NODE_ENV=production" \
  "CB_DB_DIALECT=postgres" \
  "CB_DB_HOST=127.0.0.1" \
  "CB_DB_PORT=5432" \
  "CB_DB_NAME=chartbrew" \
  "CB_DB_USERNAME=chartbrew" \
  "CB_DB_PASSWORD=${DB_PASSWORD}" \
  "CB_REDIS_HOST=127.0.0.1" \
  "CB_REDIS_PORT=6379" \
  "CB_SECRET=${CB_SECRET}" \
  "CB_ENCRYPTION_KEY=${CB_ENCRYPTION_KEY}" \
  "CB_API_HOST=127.0.0.1" \
  "CB_API_PORT=4019" \
  "CB_ALLOW_PRIVATE_NETWORK_CALLS=${CB_ALLOW_PRIVATE_NETWORK_CALLS:-true}" \
  "VITE_APP_CLIENT_HOST=${PUBLIC_URL}" \
  "CB_MCP_PUBLIC_URL=https://localhost/mcp"
pass_env app 'CB_RESTRICT_SIGNUP|CB_RESTRICT_TEAMS|CB_ADMIN_MAIL|CB_MAIL_[A-Z]+|CB_GOOGLE_[A-Z_]+|CB_OPENAI_[A-Z_]+|CB_SLACK_[A-Z_]+|CB_DATA_API_[A-Z_]+'
printf '%s\n' 'sh' '-c' 'cd /code/server && exec node index.js' > "$RUN/app.argv"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Make your account on the first visit; the first account is the owner."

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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='chartbrew'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE chartbrew LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE chartbrew PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='chartbrew'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE chartbrew OWNER chartbrew;"
pg_stop_local

chown redis:redis "$DATA/redis"

log "starting PostgreSQL, Redis, app and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
