#!/bin/bash
# Convoy all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7841}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7841, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/redis" "$DATA/config" "$DATA/config"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret JWT_SECRET 32
ensure_secret JWT_REFRESH_SECRET 32
ensure_secret ADMIN_PASSWORD 16
DB_PASSWORD=$(secret DB_PASSWORD)
JWT_SECRET=$(secret JWT_SECRET)
JWT_REFRESH_SECRET=$(secret JWT_REFRESH_SECRET)
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)

mkdir -p "$DATA/config"
[ -s "$DATA/config/convoy.json" ] || echo '{}' > "$DATA/config/convoy.json"

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = server ]; then
    mkdir -p "$d/etc/convoy"
    mountpoint -q "$d/etc/convoy" || mount --bind "$DATA/config" "$d/etc/convoy" 2>/dev/null \
      || log "WARNING: could not bind $DATA/config to $d/etc/convoy"
  fi
  if [ "$name" = agent ]; then
    mkdir -p "$d/etc/convoy"
    mountpoint -q "$d/etc/convoy" || mount --bind "$DATA/config" "$d/etc/convoy" 2>/dev/null \
      || log "WARNING: could not bind $DATA/config to $d/etc/convoy"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 5005 5008 5432 6379 5432 6379 "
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
  "CONVOY_HOST=${PUBLIC_URL}" \
  "CONVOY_ENV=oss" \
  "CONVOY_DB_TYPE=postgres" \
  "CONVOY_DB_SCHEME=postgres" \
  "CONVOY_DB_HOST=127.0.0.1" \
  "CONVOY_DB_PORT=5432" \
  "CONVOY_DB_USERNAME=convoy" \
  "CONVOY_DB_PASSWORD=${DB_PASSWORD}" \
  "CONVOY_DB_DATABASE=convoy" \
  "CONVOY_DB_OPTIONS=sslmode=disable&connect_timeout=30" \
  "CONVOY_REDIS_SCHEME=redis" \
  "CONVOY_REDIS_HOST=127.0.0.1" \
  "CONVOY_REDIS_PORT=6379" \
  "CONVOY_QUEUE_PROVIDER=redis" \
  "CONVOY_JWT_REALM_ENABLED=true" \
  "CONVOY_NATIVE_REALM_ENABLED=true" \
  "CONVOY_JWT_SECRET=${JWT_SECRET}" \
  "CONVOY_JWT_REFRESH_SECRET=${JWT_REFRESH_SECRET}" \
  "CONVOY_SIGNUP_ENABLED=${CONVOY_SIGNUP_ENABLED:-false}" \
  "CONVOY_LOGGER_LEVEL=${CONVOY_LOGGER_LEVEL:-error}" \
  "SSL=false" \
  "PORT=5005" \
  "AGENT_PORT=5008"
pass_env server 'CONVOY_SMTP_[A-Z_]+|CONVOY_RETENTION_ENABLED|CONVOY_RETENTION_PERIOD|CONVOY_MAX_RESPONSE_SIZE|CONVOY_API_RATE_LIMIT|CONVOY_INSTANCE_INGEST_RATE|CONVOY_MAX_RETRY_SECONDS|CONVOY_ENABLE_FEATURE_FLAG|CONVOY_LICENSE_KEY|CONVOY_GOOGLE_OAUTH_[A-Z_]+|CONVOY_PROM_DSN|CONVOY_SENTRY_DSN'
printf '%s\n' '/bin/sh' '-c' '/cmd migrate up --config /etc/convoy/convoy.json && exec /cmd server --config /etc/convoy/convoy.json' > "$RUN/server.argv"

write_env agent "$TZV" \
  "CONVOY_HOST=${PUBLIC_URL}" \
  "CONVOY_ENV=oss" \
  "CONVOY_DB_TYPE=postgres" \
  "CONVOY_DB_SCHEME=postgres" \
  "CONVOY_DB_HOST=127.0.0.1" \
  "CONVOY_DB_PORT=5432" \
  "CONVOY_DB_USERNAME=convoy" \
  "CONVOY_DB_PASSWORD=${DB_PASSWORD}" \
  "CONVOY_DB_DATABASE=convoy" \
  "CONVOY_DB_OPTIONS=sslmode=disable&connect_timeout=30" \
  "CONVOY_REDIS_SCHEME=redis" \
  "CONVOY_REDIS_HOST=127.0.0.1" \
  "CONVOY_REDIS_PORT=6379" \
  "CONVOY_QUEUE_PROVIDER=redis" \
  "CONVOY_JWT_REALM_ENABLED=true" \
  "CONVOY_NATIVE_REALM_ENABLED=true" \
  "CONVOY_JWT_SECRET=${JWT_SECRET}" \
  "CONVOY_JWT_REFRESH_SECRET=${JWT_REFRESH_SECRET}" \
  "CONVOY_SIGNUP_ENABLED=${CONVOY_SIGNUP_ENABLED:-false}" \
  "CONVOY_LOGGER_LEVEL=${CONVOY_LOGGER_LEVEL:-error}" \
  "SSL=false" \
  "PORT=5005" \
  "AGENT_PORT=5008"
pass_env agent 'CONVOY_SMTP_[A-Z_]+|CONVOY_RETENTION_ENABLED|CONVOY_RETENTION_PERIOD|CONVOY_MAX_RESPONSE_SIZE|CONVOY_API_RATE_LIMIT|CONVOY_INSTANCE_INGEST_RATE|CONVOY_MAX_RETRY_SECONDS|CONVOY_ENABLE_FEATURE_FLAG|CONVOY_LICENSE_KEY|CONVOY_GOOGLE_OAUTH_[A-Z_]+|CONVOY_PROM_DSN|CONVOY_SENTRY_DSN'
echo server > "$RUN/agent.rootfs"
printf '%s\n' '/cmd' 'agent' '--config' '/etc/convoy/convoy.json' > "$RUN/agent.argv"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "Email" "superuser@default.com"
cred_add "Password" "$ADMIN_PASSWORD"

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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='convoy'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE convoy LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE convoy PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='convoy'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE convoy OWNER convoy;"
pg_psql -d convoy -c 'CREATE EXTENSION IF NOT EXISTS "pgcrypto";'
pg_stop_local

chown redis:redis "$DATA/redis"


log "starting PostgreSQL, Redis, server, agent and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
