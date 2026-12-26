#!/bin/bash
# IceStore start script for Relaticle. Runs as root, once per start:
#
#   - /data/secrets.env: APP_KEY and the database password, made on first
#     start. APP_KEY set in the app settings wins.
#   - APP_URL comes from PUBLIC_URL, and TRUSTED_HOSTS gets its host plus
#     localhost: Relaticle answers only on those names. While PUBLIC_URL
#     still has [ZIMAOS-IP-ADDRESS], localhost is used and the log says
#     what to do.
#   - /data/postgres and /data/redis hold the databases; uploads are in
#     their own bind folder (storage/app).
#   - every other blank variable is dropped, so Relaticle uses its default.
#
# Then upstream's entrypoint runs its setup scripts (our 45-icestore-db.sh
# starts the databases before its migrations) and s6.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PORT=7488
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/redis"
umask 077
touch "$SECRETS"
ensure_b64 APP_KEY 32
ensure_secret DB_PASSWORD 24
[ -n "${APP_KEY:-}" ] || APP_KEY="base64:$(secret APP_KEY)"
DB_PASSWORD=$(secret DB_PASSWORD)
export APP_KEY DB_PASSWORD
export DB_CONNECTION=pgsql DB_HOST=127.0.0.1 DB_PORT=5432 DB_DATABASE=relaticle DB_USERNAME=relaticle
export REDIS_HOST=127.0.0.1 REDIS_PORT=6379 CACHE_STORE=redis SESSION_DRIVER=redis QUEUE_CONNECTION=redis
export BROADCAST_CONNECTION=reverb BROADCAST_REVERB_HOST=127.0.0.1 BROADCAST_REVERB_PORT=8090 BROADCAST_REVERB_SCHEME=http
export REVERB_SERVER_HOST=127.0.0.1 REVERB_SERVER_PORT=8090
export AUTORUN_ENABLED=true AUTORUN_LARAVEL_MIGRATION=true AUTORUN_LARAVEL_MIGRATION_ISOLATION=true
export APP_ENV=production LOG_CHANNEL=stderr
umask 022

PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:$PORT}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:$PORT. Until then Relaticle only answers at http://localhost:$PORT."
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
PUBLIC_URL=${PUBLIC_URL%/}
export APP_URL=$PUBLIC_URL
host=${PUBLIC_URL#*://}; host=${host%%/*}; host=${host%:*}
export TRUSTED_HOSTS="${TRUSTED_HOSTS:+$TRUSTED_HOSTS,}$host,localhost,127.0.0.1"
[ -n "${REQUIRE_EMAIL_VERIFICATION:-}" ] || export REQUIRE_EMAIL_VERIFICATION=false
[ -n "${MAIL_MAILER:-}" ] || export MAIL_MAILER=log
case $PUBLIC_URL in
  http://*) [ -n "${SESSION_SECURE_COOKIE:-}" ] || export SESSION_SECURE_COOKIE=false ;;
esac

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

chown -R redis:redis "$DATA/redis"
chown -R www-data:www-data /var/www/html/storage/app

pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  PG_PASSWORD=$(openssl rand -hex 24) pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE relaticle LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE relaticle OWNER relaticle;"
  pg_stop_local
fi

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Open it and choose Sign up to make your account and first workspace."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/up &

exec docker-php-serversideup-entrypoint "$@"
