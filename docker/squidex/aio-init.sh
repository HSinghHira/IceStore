#!/bin/bash
# Squidex all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7822}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7822, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/mongo" "$DATA/assets"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret ADMIN_PASSWORD 9
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)

ADMIN_EMAIL=${ADMIN_EMAIL:-admin@squidex.local}
ADMIN_PASS="Sq-$(secret ADMIN_PASSWORD)"

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = mongo ]; then
    mkdir -p "$d/data/db"
    mountpoint -q "$d/data/db" || mount --bind "$DATA/mongo" "$d/data/db" 2>/dev/null \
      || log "WARNING: could not bind $DATA/mongo to $d/data/db"
  fi
  if [ "$name" = squidex ]; then
    mkdir -p "$d/app/Assets"
    mountpoint -q "$d/app/Assets" || mount --bind "$DATA/assets" "$d/app/Assets" 2>/dev/null \
      || log "WARNING: could not bind $DATA/assets to $d/app/Assets"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 5000 27017 5432 6379 "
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

write_env mongo "$TZV"
printf '%s\n' 'docker-entrypoint.sh' 'mongod' '--bind_ip' '127.0.0.1' '--wiredTigerCacheSizeGB' '0.5' '--quiet' > "$RUN/mongo.argv"

write_env squidex "$TZV" \
  "ASPNETCORE_URLS=http://127.0.0.1:5000" \
  "URLS__BASEURL=${PUBLIC_URL}" \
  "URLS__ENFORCEHTTPS=false" \
  "EVENTSTORE__TYPE=MongoDB" \
  "EVENTSTORE__MONGODB__CONFIGURATION=mongodb://127.0.0.1:27017" \
  "STORE__MONGODB__CONFIGURATION=mongodb://127.0.0.1:27017" \
  "ASSETSTORE__TYPE=Folder" \
  "ASSETSTORE__FOLDER__PATH=/app/Assets" \
  "IDENTITY__ADMINEMAIL=${ADMIN_EMAIL}" \
  "IDENTITY__ADMINPASSWORD=${ADMIN_PASS}"
pass_env squidex 'IDENTITY__[A-Z_]+|EMAIL__[A-Z_]+|UI__[A-Z_]+'

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "Email" "$ADMIN_EMAIL"
cred_add "Password" "$ADMIN_PASS"
cred_note "Sign in with these, then change the password in your profile."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

log "starting mongo, squidex and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
