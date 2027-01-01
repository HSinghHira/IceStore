#!/bin/bash
# Alexandrie all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7825}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7825, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/mysql"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret MYSQL_ROOT_PASSWORD 24
ensure_secret MYSQL_APP_PASSWORD 24
ensure_secret JWT_SECRET 48
MYSQL_ROOT_PASSWORD=$(secret MYSQL_ROOT_PASSWORD)
MYSQL_APP_PASSWORD=$(secret MYSQL_APP_PASSWORD)
JWT_SECRET=$(secret JWT_SECRET)

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = mysql ]; then
    mkdir -p "$d/var/lib/mysql"
    mountpoint -q "$d/var/lib/mysql" || mount --bind "$DATA/mysql" "$d/var/lib/mysql" 2>/dev/null \
      || log "WARNING: could not bind $DATA/mysql to $d/var/lib/mysql"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3306 8200 8201 5432 6379 "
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

write_env mysql "$TZV" \
  "MYSQL_ROOT_PASSWORD=${MYSQL_ROOT_PASSWORD}" \
  "MYSQL_DATABASE=alexandrie" \
  "MYSQL_USER=alexandrie" \
  "MYSQL_PASSWORD=${MYSQL_APP_PASSWORD}"
printf '%s\n' 'docker-entrypoint.sh' 'mysqld' '--bind-address=127.0.0.1' '--mysqlx=OFF' > "$RUN/mysql.argv"

write_env backend "$TZV" \
  "BACKEND_PORT=8201" \
  "GIN_MODE=release" \
  "JWT_SECRET=${JWT_SECRET}" \
  "COOKIE_DOMAIN=${hostport}" \
  "FRONTEND_URL=${PUBLIC_URL}" \
  "ALLOW_UNSECURE=true" \
  "DATABASE_HOST=127.0.0.1" \
  "DATABASE_PORT=3306" \
  "DATABASE_NAME=alexandrie" \
  "DATABASE_USER=alexandrie" \
  "DATABASE_PASSWORD=${MYSQL_APP_PASSWORD}"
pass_env backend 'CONFIG_[A-Z_]+|SMTP_[A-Z_]+|MINIO_[A-Z_]+'

write_env frontend "$TZV" \
  "PORT=8200" \
  "HOST=127.0.0.1" \
  "NUXT_PUBLIC_BASE_API=${PUBLIC_URL}" \
  "NUXT_PUBLIC_BASE_URL=${PUBLIC_URL}" \
  "NUXT_PUBLIC_BASE_CDN=${MINIO_PUBLIC_URL:-${PUBLIC_URL}}" \
  "NUXT_PUBLIC_CDN_ENDPOINT=/${MINIO_BUCKET:-alexandrie}/" \
  "NUXT_PUBLIC_CONFIG_DISABLE_SIGNUP_PAGE=${CONFIG_DISABLE_SIGNUP:-false}" \
  "NUXT_PUBLIC_CONFIG_DISABLE_LANDING_PAGE=${CONFIG_DISABLE_LANDING:-false}"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Make your account on the first visit."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi


log "starting mysql, backend, frontend and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
