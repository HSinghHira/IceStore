#!/bin/bash
# Pixelfed all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7834}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7834, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/redis" "$DATA/storage" "$DATA/storage" "$DATA/storage" "$DATA/storage"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret APP_SECRET 32
ensure_secret ADMIN_PASSWORD 16
DB_PASSWORD=$(secret DB_PASSWORD)
APP_SECRET=$(secret APP_SECRET)
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)

mkdir -p "$DATA/storage"
# Start from the files the image ships in storage (cities.json and others).
cp -an "${AIO_STORAGE_SEED:-/opt/pixelfed-storage-seed}/." "$DATA/storage/"
# Pixelfed's storage folder, with the folders it expects.
for d in app/public app/backups app/bouncer app/nlp app/remcache framework/cache framework/sessions framework/views logs purify debugbar; do
  mkdir -p "$DATA/storage/$d"
done
[ "${AIO_DRY_RUN:-}" = 1 ] || chown -R 33:33 "$DATA/storage"
APP_KEY="base64:$(printf '%s' "$APP_SECRET" | head -c 32 | base64)"
PF_HOST=${hostport%%:*}
ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
case $PUBLIC_URL in https://*) SECURE_COOKIE=true ;; *) SECURE_COOKIE=false ;; esac

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = web ]; then
    mkdir -p "$d/var/www/html/storage"
    mountpoint -q "$d/var/www/html/storage" || mount --bind "$DATA/storage" "$d/var/www/html/storage" 2>/dev/null \
      || log "WARNING: could not bind $DATA/storage to $d/var/www/html/storage"
  fi
  if [ "$name" = horizon ]; then
    mkdir -p "$d/var/www/html/storage"
    mountpoint -q "$d/var/www/html/storage" || mount --bind "$DATA/storage" "$d/var/www/html/storage" 2>/dev/null \
      || log "WARNING: could not bind $DATA/storage to $d/var/www/html/storage"
  fi
  if [ "$name" = scheduler ]; then
    mkdir -p "$d/var/www/html/storage"
    mountpoint -q "$d/var/www/html/storage" || mount --bind "$DATA/storage" "$d/var/www/html/storage" 2>/dev/null \
      || log "WARNING: could not bind $DATA/storage to $d/var/www/html/storage"
  fi
  if [ "$name" = setup ]; then
    mkdir -p "$d/var/www/html/storage"
    mountpoint -q "$d/var/www/html/storage" || mount --bind "$DATA/storage" "$d/var/www/html/storage" 2>/dev/null \
      || log "WARNING: could not bind $DATA/storage to $d/var/www/html/storage"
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

write_env web "$TZV" \
  "APP_ENV=production" \
  "APP_DEBUG=false" \
  "APP_KEY=${APP_KEY}" \
  "APP_URL=${PUBLIC_URL}" \
  "APP_DOMAIN=${PF_HOST}" \
  "ADMIN_DOMAIN=${PF_HOST}" \
  "SESSION_DOMAIN=${PF_HOST}" \
  "SESSION_SECURE_COOKIE=${SECURE_COOKIE}" \
  "FORCE_HTTPS_URLS=${SECURE_COOKIE}" \
  "TRUST_PROXIES=*" \
  "DB_CONNECTION=pgsql" \
  "DB_HOST=127.0.0.1" \
  "DB_PORT=5432" \
  "DB_DATABASE=pixelfed" \
  "DB_USERNAME=pixelfed" \
  "DB_PASSWORD=${DB_PASSWORD}" \
  "REDIS_CLIENT=predis" \
  "REDIS_SCHEME=tcp" \
  "REDIS_HOST=127.0.0.1" \
  "REDIS_PASSWORD=null" \
  "REDIS_PORT=6379" \
  "SESSION_DRIVER=database" \
  "CACHE_STORE=redis" \
  "QUEUE_DRIVER=redis" \
  "BROADCAST_DRIVER=log" \
  "LOG_CHANNEL=stderr" \
  "HORIZON_PREFIX=horizon-" \
  "IMAGE_DRIVER=vips" \
  "OAUTH_ENABLED=true" \
  "SSL_MODE=off" \
  "CADDY_HTTP_PORT=8081" \
  "LOG_OUTPUT_LEVEL=warn" \
  "PHP_POST_MAX_SIZE=500M" \
  "PHP_UPLOAD_MAX_FILE_SIZE=500M" \
  "PHP_OPCACHE_ENABLE=1" \
  "PHP_DATE_TIMEZONE=${TZ:-UTC}" \
  "AUTORUN_ENABLED=true" \
  "AUTORUN_LARAVEL_MIGRATION=true" \
  "AUTORUN_LARAVEL_STORAGE_LINK=true"
pass_env web 'APP_NAME|OPEN_REGISTRATION|ENFORCE_EMAIL_VERIFICATION|PF_MAX_USERS|ACTIVITY_PUB|AP_REMOTE_FOLLOW|AP_INBOX|AP_OUTBOX|AP_SHAREDINBOX|MAX_PHOTO_SIZE|MAX_ALBUM_LENGTH|MAX_CAPTION_LENGTH|IMAGE_QUALITY|PF_OPTIMIZE_IMAGES|MAIL_[A-Z_]+'

write_env horizon "$TZV" \
  "APP_ENV=production" \
  "APP_DEBUG=false" \
  "APP_KEY=${APP_KEY}" \
  "APP_URL=${PUBLIC_URL}" \
  "APP_DOMAIN=${PF_HOST}" \
  "ADMIN_DOMAIN=${PF_HOST}" \
  "SESSION_DOMAIN=${PF_HOST}" \
  "SESSION_SECURE_COOKIE=${SECURE_COOKIE}" \
  "FORCE_HTTPS_URLS=${SECURE_COOKIE}" \
  "TRUST_PROXIES=*" \
  "DB_CONNECTION=pgsql" \
  "DB_HOST=127.0.0.1" \
  "DB_PORT=5432" \
  "DB_DATABASE=pixelfed" \
  "DB_USERNAME=pixelfed" \
  "DB_PASSWORD=${DB_PASSWORD}" \
  "REDIS_CLIENT=predis" \
  "REDIS_SCHEME=tcp" \
  "REDIS_HOST=127.0.0.1" \
  "REDIS_PASSWORD=null" \
  "REDIS_PORT=6379" \
  "SESSION_DRIVER=database" \
  "CACHE_STORE=redis" \
  "QUEUE_DRIVER=redis" \
  "BROADCAST_DRIVER=log" \
  "LOG_CHANNEL=stderr" \
  "HORIZON_PREFIX=horizon-" \
  "IMAGE_DRIVER=vips" \
  "OAUTH_ENABLED=true" \
  "LOG_OUTPUT_LEVEL=warn" \
  "PHP_POST_MAX_SIZE=500M" \
  "PHP_UPLOAD_MAX_FILE_SIZE=500M" \
  "PHP_OPCACHE_ENABLE=1" \
  "PHP_DATE_TIMEZONE=${TZ:-UTC}" \
  "AUTORUN_ENABLED=false"
pass_env horizon 'APP_NAME|OPEN_REGISTRATION|ENFORCE_EMAIL_VERIFICATION|PF_MAX_USERS|ACTIVITY_PUB|AP_REMOTE_FOLLOW|AP_INBOX|AP_OUTBOX|AP_SHAREDINBOX|MAX_PHOTO_SIZE|MAX_ALBUM_LENGTH|MAX_CAPTION_LENGTH|IMAGE_QUALITY|PF_OPTIMIZE_IMAGES|MAIL_[A-Z_]+'
echo web > "$RUN/horizon.rootfs"
printf '%s\n' 'docker-php-serversideup-entrypoint' 'php' 'artisan' 'horizon' > "$RUN/horizon.argv"

write_env scheduler "$TZV" \
  "APP_ENV=production" \
  "APP_DEBUG=false" \
  "APP_KEY=${APP_KEY}" \
  "APP_URL=${PUBLIC_URL}" \
  "APP_DOMAIN=${PF_HOST}" \
  "ADMIN_DOMAIN=${PF_HOST}" \
  "SESSION_DOMAIN=${PF_HOST}" \
  "SESSION_SECURE_COOKIE=${SECURE_COOKIE}" \
  "FORCE_HTTPS_URLS=${SECURE_COOKIE}" \
  "TRUST_PROXIES=*" \
  "DB_CONNECTION=pgsql" \
  "DB_HOST=127.0.0.1" \
  "DB_PORT=5432" \
  "DB_DATABASE=pixelfed" \
  "DB_USERNAME=pixelfed" \
  "DB_PASSWORD=${DB_PASSWORD}" \
  "REDIS_CLIENT=predis" \
  "REDIS_SCHEME=tcp" \
  "REDIS_HOST=127.0.0.1" \
  "REDIS_PASSWORD=null" \
  "REDIS_PORT=6379" \
  "SESSION_DRIVER=database" \
  "CACHE_STORE=redis" \
  "QUEUE_DRIVER=redis" \
  "BROADCAST_DRIVER=log" \
  "LOG_CHANNEL=stderr" \
  "HORIZON_PREFIX=horizon-" \
  "IMAGE_DRIVER=vips" \
  "OAUTH_ENABLED=true" \
  "LOG_OUTPUT_LEVEL=warn" \
  "PHP_POST_MAX_SIZE=500M" \
  "PHP_UPLOAD_MAX_FILE_SIZE=500M" \
  "PHP_OPCACHE_ENABLE=1" \
  "PHP_DATE_TIMEZONE=${TZ:-UTC}" \
  "AUTORUN_ENABLED=false"
pass_env scheduler 'APP_NAME|OPEN_REGISTRATION|ENFORCE_EMAIL_VERIFICATION|PF_MAX_USERS|ACTIVITY_PUB|AP_REMOTE_FOLLOW|AP_INBOX|AP_OUTBOX|AP_SHAREDINBOX|MAX_PHOTO_SIZE|MAX_ALBUM_LENGTH|MAX_CAPTION_LENGTH|IMAGE_QUALITY|PF_OPTIMIZE_IMAGES|MAIL_[A-Z_]+'
echo web > "$RUN/scheduler.rootfs"
printf '%s\n' 'docker-php-serversideup-entrypoint' 'php' 'artisan' 'schedule:work' > "$RUN/scheduler.argv"

write_env setup "$TZV" \
  "APP_ENV=production" \
  "APP_DEBUG=false" \
  "APP_KEY=${APP_KEY}" \
  "APP_URL=${PUBLIC_URL}" \
  "APP_DOMAIN=${PF_HOST}" \
  "ADMIN_DOMAIN=${PF_HOST}" \
  "SESSION_DOMAIN=${PF_HOST}" \
  "SESSION_SECURE_COOKIE=${SECURE_COOKIE}" \
  "FORCE_HTTPS_URLS=${SECURE_COOKIE}" \
  "TRUST_PROXIES=*" \
  "DB_CONNECTION=pgsql" \
  "DB_HOST=127.0.0.1" \
  "DB_PORT=5432" \
  "DB_DATABASE=pixelfed" \
  "DB_USERNAME=pixelfed" \
  "DB_PASSWORD=${DB_PASSWORD}" \
  "REDIS_CLIENT=predis" \
  "REDIS_SCHEME=tcp" \
  "REDIS_HOST=127.0.0.1" \
  "REDIS_PASSWORD=null" \
  "REDIS_PORT=6379" \
  "SESSION_DRIVER=database" \
  "CACHE_STORE=redis" \
  "QUEUE_DRIVER=redis" \
  "BROADCAST_DRIVER=log" \
  "LOG_CHANNEL=stderr" \
  "HORIZON_PREFIX=horizon-" \
  "IMAGE_DRIVER=vips" \
  "OAUTH_ENABLED=true" \
  "LOG_OUTPUT_LEVEL=warn" \
  "PHP_POST_MAX_SIZE=500M" \
  "PHP_UPLOAD_MAX_FILE_SIZE=500M" \
  "PHP_OPCACHE_ENABLE=1" \
  "PHP_DATE_TIMEZONE=${TZ:-UTC}" \
  "AUTORUN_ENABLED=false" \
  "PF_ADMIN_EMAIL=${ADMIN_EMAIL}" \
  "PF_ADMIN_PASSWORD=${ADMIN_PASSWORD}"
pass_env setup 'APP_NAME|OPEN_REGISTRATION|ENFORCE_EMAIL_VERIFICATION|PF_MAX_USERS|ACTIVITY_PUB|AP_REMOTE_FOLLOW|AP_INBOX|AP_OUTBOX|AP_SHAREDINBOX|MAX_PHOTO_SIZE|MAX_ALBUM_LENGTH|MAX_CAPTION_LENGTH|IMAGE_QUALITY|PF_OPTIMIZE_IMAGES|MAIL_[A-Z_]+'
echo web > "$RUN/setup.rootfs"
printf '%s\n' '/bin/sh' '-c' 'cd /var/www/html; m=storage/.icestore-setup-done; if [ ! -f "$m" ]; then php artisan instance:actor && { [ -f storage/oauth-private.key ] || php artisan passport:keys --force; } && { php artisan passport:client --personal --name="Pixelfed Personal Access Client" --no-interaction || true; } && { php artisan import:cities || true; } && php artisan user:create --name=admin --username=admin --email="$PF_ADMIN_EMAIL" --password="$PF_ADMIN_PASSWORD" --is_admin=1 --confirm_email=1 && touch "$m" && echo "setup finished: admin account made"; fi; exec sleep infinity' > "$RUN/setup.argv"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "Email" "$ADMIN_EMAIL"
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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='pixelfed'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE pixelfed LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE pixelfed PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='pixelfed'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE pixelfed OWNER pixelfed;"
pg_stop_local

chown redis:redis "$DATA/redis"


log "starting PostgreSQL, Redis, web, horizon, scheduler, setup and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
