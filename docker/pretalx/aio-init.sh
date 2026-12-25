#!/bin/bash
# pretalx all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7809}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7809, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/redis" "$DATA/pretalx"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASS 12
DB_PASSWORD=$(secret DB_PASSWORD)
ADMIN_PASS=$(secret ADMIN_PASS)

ADMIN_EMAIL_V=${ADMIN_EMAIL:-admin@example.com}

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = web ]; then
    mkdir -p "$d/data"
    mountpoint -q "$d/data" || mount --bind "$DATA/pretalx" "$d/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/pretalx to $d/data"
    own=$(awk -F: -v u='pretalxuser' '$1==u||$3==u{print $3":"$4; exit}' "$d/etc/passwd" 2>/dev/null || true)
    [ -n "$own" ] && chown -R "$own" "$DATA/pretalx" 2>/dev/null || true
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

write_env web "$TZV" \
  "HOME=/pretalx" \
  "PRETALX_DATA_DIR=/data" \
  "PRETALX_SITE_URL=${PUBLIC_URL}" \
  "PRETALX_DB_TYPE=postgresql" \
  "PRETALX_DB_NAME=pretalx" \
  "PRETALX_DB_USER=pretalx" \
  "PRETALX_DB_PASS=${DB_PASSWORD}" \
  "PRETALX_DB_HOST=127.0.0.1" \
  "PRETALX_DB_PORT=5432" \
  "PRETALX_REDIS=redis://127.0.0.1:6379/0" \
  "PRETALX_REDIS_SESSIONS=True" \
  "PRETALX_CELERY_BROKER=redis://127.0.0.1:6379/1" \
  "PRETALX_CELERY_BACKEND=redis://127.0.0.1:6379/2" \
  "PRETALX_TRUSTED_PROXY_COUNT=1" \
  "PRETALX_TIME_ZONE=${TZ:-UTC}" \
  "GUNICORN_WORKERS=${GUNICORN_WORKERS:-2}" \
  "GUNICORN_BIND_ADDR=127.0.0.1:8000" \
  "DJANGO_SUPERUSER_EMAIL=${ADMIN_EMAIL_V}" \
  "DJANGO_SUPERUSER_PASSWORD=${ADMIN_PASS}" \
  "PRETALX_INIT_ORGANISER_NAME=${PRETALX_INIT_ORGANISER_NAME:-My organiser}" \
  "PRETALX_INIT_ORGANISER_SLUG=${PRETALX_INIT_ORGANISER_SLUG:-organiser}"
pass_env web 'PRETALX_MAIL_[A-Z_]+|PRETALX_LANGUAGE_CODE|PRETALX_FILE_UPLOAD_LIMIT'
printf '%s\n' '/bin/bash' '-c' 'cd /pretalx/src; mkdir -p /data/logs /data/media; python3 -m pretalx migrate --noinput || exit 1; if [ ! -f /data/.icestore-init-done ]; then python3 -m pretalx init --noinput && touch /data/.icestore-init-done; fi; AUTOMIGRATE=no exec /usr/local/bin/pretalx webworker' > "$RUN/web.argv"

write_env worker "$TZV" \
  "HOME=/pretalx" \
  "PRETALX_DATA_DIR=/data" \
  "PRETALX_SITE_URL=${PUBLIC_URL}" \
  "PRETALX_DB_TYPE=postgresql" \
  "PRETALX_DB_NAME=pretalx" \
  "PRETALX_DB_USER=pretalx" \
  "PRETALX_DB_PASS=${DB_PASSWORD}" \
  "PRETALX_DB_HOST=127.0.0.1" \
  "PRETALX_DB_PORT=5432" \
  "PRETALX_REDIS=redis://127.0.0.1:6379/0" \
  "PRETALX_REDIS_SESSIONS=True" \
  "PRETALX_CELERY_BROKER=redis://127.0.0.1:6379/1" \
  "PRETALX_CELERY_BACKEND=redis://127.0.0.1:6379/2" \
  "PRETALX_TRUSTED_PROXY_COUNT=1" \
  "PRETALX_TIME_ZONE=${TZ:-UTC}" \
  "GUNICORN_WORKERS=${GUNICORN_WORKERS:-2}" \
  "GUNICORN_BIND_ADDR=127.0.0.1:8000" \
  "DJANGO_SUPERUSER_EMAIL=${ADMIN_EMAIL_V}" \
  "DJANGO_SUPERUSER_PASSWORD=${ADMIN_PASS}" \
  "PRETALX_INIT_ORGANISER_NAME=${PRETALX_INIT_ORGANISER_NAME:-My organiser}" \
  "PRETALX_INIT_ORGANISER_SLUG=${PRETALX_INIT_ORGANISER_SLUG:-organiser}"
echo web > "$RUN/worker.rootfs"
printf '%s\n' '/usr/local/bin/pretalx' 'taskworker' > "$RUN/worker.argv"

write_env cron "$TZV" \
  "HOME=/pretalx" \
  "PRETALX_DATA_DIR=/data" \
  "PRETALX_SITE_URL=${PUBLIC_URL}" \
  "PRETALX_DB_TYPE=postgresql" \
  "PRETALX_DB_NAME=pretalx" \
  "PRETALX_DB_USER=pretalx" \
  "PRETALX_DB_PASS=${DB_PASSWORD}" \
  "PRETALX_DB_HOST=127.0.0.1" \
  "PRETALX_DB_PORT=5432" \
  "PRETALX_REDIS=redis://127.0.0.1:6379/0" \
  "PRETALX_REDIS_SESSIONS=True" \
  "PRETALX_CELERY_BROKER=redis://127.0.0.1:6379/1" \
  "PRETALX_CELERY_BACKEND=redis://127.0.0.1:6379/2" \
  "PRETALX_TRUSTED_PROXY_COUNT=1" \
  "PRETALX_TIME_ZONE=${TZ:-UTC}" \
  "GUNICORN_WORKERS=${GUNICORN_WORKERS:-2}" \
  "GUNICORN_BIND_ADDR=127.0.0.1:8000" \
  "DJANGO_SUPERUSER_EMAIL=${ADMIN_EMAIL_V}" \
  "DJANGO_SUPERUSER_PASSWORD=${ADMIN_PASS}" \
  "PRETALX_INIT_ORGANISER_NAME=${PRETALX_INIT_ORGANISER_NAME:-My organiser}" \
  "PRETALX_INIT_ORGANISER_SLUG=${PRETALX_INIT_ORGANISER_SLUG:-organiser}"
echo web > "$RUN/cron.rootfs"
printf '%s\n' '/bin/bash' '-c' 'while true; do /usr/local/bin/pretalx cron; sleep 300; done' > "$RUN/cron.argv"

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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='pretalx'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE pretalx LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE pretalx PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='pretalx'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE pretalx OWNER pretalx;"
pg_stop_local

chown redis:redis "$DATA/redis"

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "Admin page" "${PUBLIC_URL}/orga/"
cred_add "Email" "$ADMIN_EMAIL_V"
cred_add "Password" "$ADMIN_PASS"
cred_note "The first start takes a few minutes while the database is set up."

log "starting PostgreSQL, Redis, web, worker, cron and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
