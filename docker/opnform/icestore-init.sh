#!/bin/bash
# IceStore start script for OpnForm. Runs as root, once per start:
#
#   - /data/secrets.env: APP_KEY, JWT_SECRET, the client/API shared secret
#     and the database password, made on first start.
#   - APP_URL and FRONT_URL come from PUBLIC_URL; form links you share use
#     it. While it still has [ZIMAOS-IP-ADDRESS], localhost is used and the
#     log says what to do. The web client itself follows the browser.
#   - /data/storage is the API's storage (uploads, OAuth keys),
#     /data/postgres and /data/redis the databases.
#   - every other blank variable is dropped, so OpnForm uses its default.
#
# Then supervisord runs everything (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PORT=7487
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/redis" "$DATA/storage"
umask 077
touch "$SECRETS"
ensure_b64 APP_KEY 32
ensure_secret JWT_SECRET 32
ensure_secret API_SECRET 24
ensure_secret DB_PASSWORD 24
[ -n "${APP_KEY:-}" ] || APP_KEY="base64:$(secret APP_KEY)"
[ -n "${JWT_SECRET:-}" ] || JWT_SECRET=$(secret JWT_SECRET)
DB_PASSWORD=$(secret DB_PASSWORD)
FRONT_API_SECRET=$(secret API_SECRET)
export APP_KEY JWT_SECRET DB_PASSWORD FRONT_API_SECRET NUXT_API_SECRET=$FRONT_API_SECRET
export DB_CONNECTION=pgsql DB_HOST=127.0.0.1 DB_PORT=5432 DB_DATABASE=opnform DB_USERNAME=opnform
export REDIS_HOST=127.0.0.1 REDIS_PORT=6379
export CACHE_DRIVER=redis QUEUE_CONNECTION=redis SESSION_DRIVER=redis
export APP_ENV=production SELF_HOSTED=true LOG_CHANNEL=errorlog
export NUXT_PUBLIC_APP_URL=/ NUXT_PUBLIC_API_BASE=/api NUXT_PRIVATE_API_BASE=http://127.0.0.1:8080/api
export NUXT_PUBLIC_ENV=production HOST=127.0.0.1 PORT=3000 NITRO_HOST=127.0.0.1 NITRO_PORT=3000
umask 022

PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:$PORT}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:$PORT. Until then the form links OpnForm shows point at localhost."
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
PUBLIC_URL=${PUBLIC_URL%/}
export APP_URL=$PUBLIC_URL FRONT_URL=$PUBLIC_URL
[ -n "${MAIL_MAILER:-}" ] || export MAIL_MAILER=log
[ -n "${PHP_UPLOAD_MAX_FILESIZE:-}" ] || export PHP_UPLOAD_MAX_FILESIZE=64M
[ -n "${PHP_POST_MAX_SIZE:-}" ] || export PHP_POST_MAX_SIZE=64M

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# The API's storage lives in /data/storage.
st=/usr/share/nginx/html/storage
if [ ! -L "$st" ]; then
  [ -n "$(ls -A "$DATA/storage")" ] || cp -a /opt/opnform-storage/. "$DATA/storage/"
  rm -rf "$st"
  ln -s "$DATA/storage" "$st"
fi
chown -R www-data:www-data "$DATA/storage"
chown -R redis:redis "$DATA/redis"

pg_setup /usr/libexec/postgresql18 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  PG_PASSWORD=$(openssl rand -hex 24) pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE opnform LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE opnform OWNER opnform;"
  pg_stop_local
fi

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Open it and register: the first account becomes the admin. After that, new people join by invite."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
