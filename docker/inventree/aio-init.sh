#!/bin/bash
# InvenTree all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7807}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7807, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/redis" "$DATA/inventree"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASS 12
DB_PASSWORD=$(secret DB_PASSWORD)
ADMIN_PASS=$(secret ADMIN_PASS)

ADMIN_EMAIL_V=${ADMIN_EMAIL:-admin@example.com}
ADMIN_USER_V=${INVENTREE_ADMIN_USER:-admin}

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = server ]; then
    mkdir -p "$d/home/inventree/data"
    mountpoint -q "$d/home/inventree/data" || mount --bind "$DATA/inventree" "$d/home/inventree/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/inventree to $d/home/inventree/data"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 8000 5432 6379 5432 6379 "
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
  "HOME=/root" \
  "INVENTREE_SITE_URL=${PUBLIC_URL}" \
  "INVENTREE_WEB_ADDR=127.0.0.1" \
  "INVENTREE_WEB_PORT=8000" \
  "INVENTREE_DB_ENGINE=postgresql" \
  "INVENTREE_DB_NAME=inventree" \
  "INVENTREE_DB_HOST=127.0.0.1" \
  "INVENTREE_DB_PORT=5432" \
  "INVENTREE_DB_USER=inventree" \
  "INVENTREE_DB_PASSWORD=${DB_PASSWORD}" \
  "INVENTREE_CACHE_ENABLED=True" \
  "INVENTREE_CACHE_HOST=127.0.0.1" \
  "INVENTREE_CACHE_PORT=6379" \
  "INVENTREE_USE_X_FORWARDED_HOST=True" \
  "INVENTREE_USE_X_FORWARDED_PORT=True" \
  "INVENTREE_USE_X_FORWARDED_PROTO=True" \
  "INVENTREE_AUTO_UPDATE=True" \
  "INVENTREE_GUNICORN_WORKERS=${INVENTREE_GUNICORN_WORKERS:-2}" \
  "INVENTREE_BACKGROUND_WORKERS=${INVENTREE_BACKGROUND_WORKERS:-2}" \
  "INVENTREE_LOG_LEVEL=${INVENTREE_LOG_LEVEL:-WARNING}" \
  "INVENTREE_PLUGINS_ENABLED=${INVENTREE_PLUGINS_ENABLED:-True}" \
  "INVENTREE_ADMIN_USER=${ADMIN_USER_V}" \
  "INVENTREE_ADMIN_EMAIL=${ADMIN_EMAIL_V}" \
  "INVENTREE_ADMIN_PASSWORD=${ADMIN_PASS}" \
  "INVENTREE_SERVER=http://127.0.0.1:8000"
pass_env server 'INVENTREE_EMAIL_[A-Z_]+'
printf '%s\n' '/bin/bash' './init.sh' 'sh' '-c' 'cd /home/inventree/src/backend/InvenTree && python3 manage.py migrate --noinput && python3 manage.py collectstatic --noinput -v 0 && cd /home/inventree && exec gunicorn -c ./gunicorn.conf.py InvenTree.wsgi -b 127.0.0.1:8000 --chdir /home/inventree/src/backend/InvenTree' > "$RUN/server.argv"

write_env worker "$TZV" \
  "HOME=/root" \
  "INVENTREE_SITE_URL=${PUBLIC_URL}" \
  "INVENTREE_DB_ENGINE=postgresql" \
  "INVENTREE_DB_NAME=inventree" \
  "INVENTREE_DB_HOST=127.0.0.1" \
  "INVENTREE_DB_PORT=5432" \
  "INVENTREE_DB_USER=inventree" \
  "INVENTREE_DB_PASSWORD=${DB_PASSWORD}" \
  "INVENTREE_CACHE_ENABLED=True" \
  "INVENTREE_CACHE_HOST=127.0.0.1" \
  "INVENTREE_CACHE_PORT=6379" \
  "INVENTREE_BACKGROUND_WORKERS=${INVENTREE_BACKGROUND_WORKERS:-2}" \
  "INVENTREE_LOG_LEVEL=${INVENTREE_LOG_LEVEL:-WARNING}" \
  "INVENTREE_PLUGINS_ENABLED=${INVENTREE_PLUGINS_ENABLED:-True}"
pass_env worker 'INVENTREE_EMAIL_[A-Z_]+'
echo server > "$RUN/worker.rootfs"
printf '%s\n' '/bin/bash' './init.sh' 'sh' '-c' 'cd /home/inventree/src/backend/InvenTree && exec python3 manage.py qcluster' > "$RUN/worker.argv"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "User" "$ADMIN_USER_V"
cred_add "Password" "$ADMIN_PASS"
cred_note "The first start takes a few minutes while the database is set up."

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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='inventree'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE inventree LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE inventree PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='inventree'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE inventree OWNER inventree;"
pg_stop_local

chown redis:redis "$DATA/redis"

log "starting PostgreSQL, Redis, server, worker and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
