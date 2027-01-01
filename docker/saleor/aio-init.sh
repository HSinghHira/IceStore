#!/bin/bash
# Saleor all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7827}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/redis" "$DATA/media" "$DATA/keys"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret SECRET_KEY 48
ensure_secret ADMIN_PASSWORD 12
DB_PASSWORD=$(secret DB_PASSWORD)
SECRET_KEY=$(secret SECRET_KEY)
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)

# Saleor signs tokens with an RSA key; the API reads it from a file below.
mkdir -p "$DATA/keys" "$DATA/media"
if [ ! -s "$DATA/keys/rsa.pem" ]; then
  openssl genrsa -out "$DATA/keys/rsa.pem" 3072 2>/dev/null
fi
chmod 644 "$DATA/keys/rsa.pem"
chmod 755 "$DATA/keys" "$DATA/media"
PUBLIC_HOST=${hostport%%:*}
ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = api ]; then
    mkdir -p "$d/app/media"
    mountpoint -q "$d/app/media" || mount --bind "$DATA/media" "$d/app/media" 2>/dev/null \
      || log "WARNING: could not bind $DATA/media to $d/app/media"
    mkdir -p "$d/app/keys"
    mountpoint -q "$d/app/keys" || mount --bind "$DATA/keys" "$d/app/keys" 2>/dev/null \
      || log "WARNING: could not bind $DATA/keys to $d/app/keys"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 8000 5432 6379 "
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

write_env api "$TZV" \
  "DEBUG=False" \
  "SECRET_KEY=${SECRET_KEY}" \
  "DATABASE_URL=postgres://saleor:${DB_PASSWORD}@127.0.0.1:5432/saleor" \
  "CACHE_URL=redis://127.0.0.1:6379/0" \
  "CELERY_BROKER_URL=redis://127.0.0.1:6379/1" \
  "PUBLIC_URL=${PUBLIC_URL}" \
  "ALLOWED_HOSTS=*" \
  "ALLOWED_CLIENT_HOSTS=${ALLOWED_CLIENT_HOSTS:-localhost,127.0.0.1,${PUBLIC_HOST}}" \
  "DASHBOARD_URL=${PUBLIC_URL}/dashboard/" \
  "DEFAULT_FROM_EMAIL=${DEFAULT_FROM_EMAIL:-noreply@example.com}" \
  "ADMIN_EMAIL=${ADMIN_EMAIL}" \
  "DJANGO_SUPERUSER_PASSWORD=${ADMIN_PASSWORD}"
pass_env api 'EMAIL_URL|DEFAULT_CURRENCY|DEFAULT_COUNTRY|HTTP_IP_FILTER_ENABLED'
printf '%s\n' '/bin/sh' '-c' 'export RSA_PRIVATE_KEY="$(cat /app/keys/rsa.pem)" && python3 manage.py migrate --noinput && (python3 manage.py createsuperuser --noinput --email "$ADMIN_EMAIL" 2>/dev/null && echo created the first admin || true) && exec uvicorn saleor.asgi:application --host=127.0.0.1 --port=8000 --workers=2 --lifespan=on --ws=none --no-server-header --no-access-log --timeout-keep-alive=35' > "$RUN/api.argv"

write_env worker "$TZV" \
  "DEBUG=False" \
  "SECRET_KEY=${SECRET_KEY}" \
  "DATABASE_URL=postgres://saleor:${DB_PASSWORD}@127.0.0.1:5432/saleor" \
  "CACHE_URL=redis://127.0.0.1:6379/0" \
  "CELERY_BROKER_URL=redis://127.0.0.1:6379/1" \
  "PUBLIC_URL=${PUBLIC_URL}" \
  "ALLOWED_HOSTS=*" \
  "ALLOWED_CLIENT_HOSTS=${ALLOWED_CLIENT_HOSTS:-localhost,127.0.0.1,${PUBLIC_HOST}}" \
  "DASHBOARD_URL=${PUBLIC_URL}/dashboard/" \
  "DEFAULT_FROM_EMAIL=${DEFAULT_FROM_EMAIL:-noreply@example.com}" \
  "ADMIN_EMAIL=${ADMIN_EMAIL}" \
  "DJANGO_SUPERUSER_PASSWORD=${ADMIN_PASSWORD}"
pass_env worker 'EMAIL_URL|DEFAULT_CURRENCY|DEFAULT_COUNTRY|HTTP_IP_FILTER_ENABLED'
echo api > "$RUN/worker.rootfs"
printf '%s\n' '/bin/sh' '-c' 'export RSA_PRIVATE_KEY="$(cat /app/keys/rsa.pem)" && exec celery -A saleor --app=saleor.celeryconf:app worker --loglevel=info -B --concurrency=2' > "$RUN/worker.argv"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "Dashboard" "$PUBLIC_URL/dashboard/"
cred_add "Email" "$ADMIN_EMAIL"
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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='saleor'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE saleor LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE saleor PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='saleor'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE saleor OWNER saleor;"
pg_stop_local

chown redis:redis "$DATA/redis"


log "starting PostgreSQL, Redis, api, worker and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
