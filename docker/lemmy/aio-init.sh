#!/bin/bash
# Lemmy all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7801}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7801, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/pictrs" "$DATA/lemmy-config"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret PICTRS_KEY 24
ensure_secret ADMIN_PASS 12
DB_PASSWORD=$(secret DB_PASSWORD)
PICTRS_KEY=$(secret PICTRS_KEY)
ADMIN_PASS=$(secret ADMIN_PASS)

ADMIN_USERNAME_V=${ADMIN_USERNAME:-admin}
ADMIN_PASSWORD_V=${ADMIN_PASSWORD:-$ADMIN_PASS}
SITE_NAME_V=${SITE_NAME:-My Lemmy}
LEMMY_HOST=$hostport
case $PUBLIC_URL in https://*) UI_HTTPS=true ;; *) UI_HTTPS=false ;; esac
mkdir -p "$DATA/lemmy-config"
smtp=""
if [ -n "${LEMMY_SMTP_SERVER:-}" ]; then
  smtp="email: {
    smtp_server: \"$LEMMY_SMTP_SERVER\"
    smtp_login: \"${LEMMY_SMTP_LOGIN:-}\"
    smtp_password: \"${LEMMY_SMTP_PASSWORD:-}\"
    smtp_from_address: \"${LEMMY_SMTP_FROM:-noreply@localhost}\"
    tls_type: \"${LEMMY_SMTP_TLS:-starttls}\"
  }"
fi
# config.hjson is rewritten on every start from the settings above. The
# setup block only acts while the database has no admin yet.
cat > "$DATA/lemmy-config/config.hjson" <<HJSON
{
  database: {
    uri: "postgresql://lemmy:$DB_PASSWORD@127.0.0.1:5432/lemmy"
  }
  hostname: "$LEMMY_HOST"
  bind: "127.0.0.1"
  port: 8536
  tls_enabled: $UI_HTTPS
  pictrs: {
    url: "http://127.0.0.1:8090/"
    api_key: "$PICTRS_KEY"
  }
  setup: {
    admin_username: "$ADMIN_USERNAME_V"
    admin_password: "$ADMIN_PASSWORD_V"
    site_name: "$SITE_NAME_V"
  }
  $smtp
}
HJSON
chmod 644 "$DATA/lemmy-config/config.hjson"

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = pictrs ]; then
    mkdir -p "$d/mnt"
    mountpoint -q "$d/mnt" || mount --bind "$DATA/pictrs" "$d/mnt" 2>/dev/null \
      || log "WARNING: could not bind $DATA/pictrs to $d/mnt"
    own=$(awk -F: -v u='app' '$1==u||$3==u{print $3":"$4; exit}' "$d/etc/passwd" 2>/dev/null || true)
    [ -n "$own" ] && chown -R "$own" "$DATA/pictrs" 2>/dev/null || true
  fi
  if [ "$name" = lemmy ]; then
    mkdir -p "$d/config"
    mountpoint -q "$d/config" || mount --bind "$DATA/lemmy-config" "$d/config" 2>/dev/null \
      || log "WARNING: could not bind $DATA/lemmy-config to $d/config"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 1234 8536 8090 5432 6379 "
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

write_env pictrs "$TZV" \
  "PICTRS__SERVER__ADDRESS=127.0.0.1:8090" \
  "PICTRS__SERVER__API_KEY=${PICTRS_KEY}" \
  "PICTRS__MEDIA__VIDEO_CODEC=vp9" \
  "PICTRS__MEDIA__GIF__MAX_WIDTH=256" \
  "PICTRS__MEDIA__GIF__MAX_HEIGHT=256" \
  "PICTRS__MEDIA__GIF__MAX_AREA=65536" \
  "PICTRS__MEDIA__GIF__MAX_FRAME_COUNT=400"

write_env lemmy "$TZV" \
  "LEMMY_CONFIG_LOCATION=/config/config.hjson" \
  "RUST_LOG=${RUST_LOG:-warn}"

write_env ui "$TZV" \
  "LEMMY_UI_HOST=127.0.0.1:1234" \
  "LEMMY_UI_LEMMY_INTERNAL_HOST=127.0.0.1:8536" \
  "LEMMY_UI_LEMMY_EXTERNAL_HOST=${LEMMY_HOST}" \
  "LEMMY_UI_HTTPS=${UI_HTTPS}"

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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='lemmy'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE lemmy LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE lemmy PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='lemmy'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE lemmy OWNER lemmy;"
pg_stop_local

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "User" "$ADMIN_USERNAME_V"
cred_add "Password" "$ADMIN_PASSWORD_V"
cred_note "This password is only used to make the admin on the first start. If you changed it in Lemmy, use that one."

log "starting PostgreSQL, pictrs, lemmy, ui and the gateway"
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
