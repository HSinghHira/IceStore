#!/bin/bash
# BookLogr all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7800}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/booklogr"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret AUTH_SECRET_KEY 32
AUTH_SECRET_KEY=$(secret AUTH_SECRET_KEY)

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = api ]; then
    mkdir -p "$d/app/instance"
    mountpoint -q "$d/app/instance" || mount --bind "$DATA/booklogr" "$d/app/instance" 2>/dev/null \
      || log "WARNING: could not bind $DATA/booklogr to $d/app/instance"
  fi
  if [ "$name" = web ]; then
    # The web image's nginx also listens on [::]:80, which fails where
    # the host has IPv6 turned off; the gateway only needs 127.0.0.1.
    sed -i -e '/listen \[::\]:80/d' -e 's/listen 80;/listen 127.0.0.1:80;/' "$d/etc/nginx/conf.d/default.conf"
    rm -f "$d/docker-entrypoint.d/10-listen-on-ipv6-by-default.sh"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 5000 80 5432 6379 "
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
  "DATABASE_URL=sqlite:///books.db" \
  "AUTH_SECRET_KEY=${AUTH_SECRET_KEY}" \
  "AUTH_ALLOW_REGISTRATION=${AUTH_ALLOW_REGISTRATION:-True}" \
  "EXPORT_FOLDER=export_data"
pass_env api 'AUTH_REQUIRE_VERIFICATION|SINGLE_USER_MODE|MAIL_[A-Z_]+|GOOGLE_CLIENT_[A-Z_]+|OIDC_[A-Z_]+'

write_env web "$TZV" \
  "BL_DEMO_MODE=false" \
  "BL_ALLOW_REGISTRATION=${AUTH_ALLOW_REGISTRATION:-True}" \
  "BL_GOOGLE_ID=${GOOGLE_CLIENT_ID:-}" \
  "BL_OIDC_CLIENT_ID=${OIDC_CLIENT_ID:-}"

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

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Make your account on the first visit."

log "starting api, web and the gateway"
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
