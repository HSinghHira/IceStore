#!/bin/bash
# First thing that runs in the container. Makes secrets, writes each
# service's environment, then hands over to supervisord. run-svc makes the
# MongoDB replica set on the first start.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
META=${AIO_META:-/opt/meta}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
GATEWAY_PORT=8080

# Shared IceStore helpers (docker/_common/lib.sh): log, ensure_secret, secret,
# cred_add, prep_chroots.
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ZimaOS passes settings left empty as empty strings; drop them so the
# defaults apply (Rocket.Chat would read an empty OVERWRITE_SETTING_* as set).
for v in $(env | sed -n 's/^\([A-Za-z][A-Za-z0-9_]*\)=$/\1/p'); do
  case $v in PATH|HOME) ;; *) unset "$v" ;; esac
done

# ---- public address: Rocket.Chat's ROOT_URL ----
# Rocket.Chat puts this address in links, emails, push notifications and the
# mobile apps' server check, so it must be the address people type. The
# compose file ships the [ZIMAOS-IP-ADDRESS] placeholder; until it is
# replaced Rocket.Chat runs on localhost and other addresses get a note.
PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7028}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings"
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}
hostport=${hostport%%/*}
host=${hostport%:*}
case $host in
  localhost|127.0.0.1)
    log "PUBLIC_URL uses localhost, so Rocket.Chat only works on this server; set it to http://[ZIMAOS-IP-ADDRESS]:7028 with your IP" ;;
  *) log "Rocket.Chat works at $PUBLIC_URL (open it at exactly that address)" ;;
esac

# ---- one folder per stateful service under /data ----
# mongo/ holds every message, user, setting and (by default, in GridFS) every
# uploaded file; uploads/ is used when File Upload storage is set to
# FileSystem.
STATE=$DATA/state
mkdir -p "$STATE/overrides" "$DATA/mongo" "$DATA/uploads"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

# ---- secrets: made once, kept in /data/state/secrets.env forever ----
# ADMIN_PASSWORD is the first admin's password. Rocket.Chat only uses it
# while there is no admin yet; change it in Rocket.Chat afterwards.
ensure_secret ADMIN_PASSWORD 12
ADMIN_USER=${ADMIN_USERNAME:-admin}
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
LOGIN_FILE=$DATA/admin-login.txt
if [ ! -s "$LOGIN_FILE" ]; then
  printf 'Rocket.Chat first admin\nusername: %s\npassword: %s\n(change it in Rocket.Chat: avatar > Profile > Password)\n' \
    "$ADMIN_USER" "$ADMIN_PASSWORD" > "$LOGIN_FILE"
  chmod 600 "$LOGIN_FILE"
fi

# ---- CREDENTIALS banner, printed on every boot once the app answers ----
SHOW_URL=$(cred_url "$PUBLIC_URL")
cred_reset
cred_add URL "$SHOW_URL"
cred_add USERNAME "$ADMIN_USER"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "The first admin, made on the first start. Also saved in the Files app: AppData/rocketchat/data/admin-login.txt"
cred_note "After signing in, the setup wizard asks about your organization; registering with Rocket.Chat Cloud is optional."

# ---- hostnames from upstream's compose, all pointed at 127.0.0.1 ----
if ! grep -q ' mongodb' "$HOSTS"; then
  echo "127.0.0.1 mongo mongodb rocketchat" >> "$HOSTS"
fi

# ---- chroot services: the generic part is prep_chroots (lib.sh) ----
chroot_extra() {
  local d=$1 name=$2 ids
  # APP-SPECIFIC: keep MongoDB's data and Rocket.Chat's file uploads in
  # /data. The mongo entrypoint gives /data/db to mongodb itself; the
  # rocketchat image runs as its own user, so its folder is handed over here.
  case $name in
    mongo)
      mkdir -p "$d/data/db"
      mountpoint -q "$d/data/db" || mount --bind "$DATA/mongo" "$d/data/db"
      ;;
    rocketchat)
      mkdir -p "$d/app/uploads"
      mountpoint -q "$d/app/uploads" || mount --bind "$DATA/uploads" "$d/app/uploads"
      ids=$(awk -F: '$1=="rocketchat" {print $3":"$4; exit}' "$d/etc/passwd")
      [ -z "$ids" ] || chown "$ids" "$DATA/uploads"
      ;;
  esac
  return 0
}
prep_chroots

# ---- gateway: also listen on the PUBLIC_URL port, so services that call
# ---- PUBLIC_URL from inside the container reach the gateway ----
PUBLIC_PORT=""
[[ $hostport == *:* ]] && PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3000 27017 "
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != "$GATEWAY_PORT" ]; then
  case "$INTERNAL_PORTS" in
    *" $PUBLIC_PORT "*) log "PUBLIC_URL port $PUBLIC_PORT is used inside the container; internal calls to $PUBLIC_URL may fail" ;;
    *) EXTRA_LISTEN="listen $PUBLIC_PORT;"
       log "also listening on $PUBLIC_PORT inside the container so services can reach $PUBLIC_URL" ;;
  esac
fi

GUARD_FILE=$(dirname "$NGINX_OUT")/aio-guard.conf
case $host in
  localhost|127.0.0.1)
    cat > "$GUARD_FILE" <<'EOF'
if ($host !~* "^(localhost|127\.0\.0\.1)$") {
    return 503 "Rocket.Chat is not set up for this address yet.\n\nPUBLIC_URL still has no ZimaOS IP in it, so Rocket.Chat would send you to localhost.\n\nOpen the Rocket.Chat app settings in ZimaOS, set PUBLIC_URL to http://$host:7028 and save. The app restarts and then works here.\n";
}
EOF
    ;;
  *) : > "$GUARD_FILE" ;;
esac
sed_escape() { printf '%s' "$1" | sed -e 's/[\/&]/\\&/g'; }
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" \
    -e "s/@GUARD_FILE@/$(sed_escape "$GUARD_FILE")/g" \
    "$NGINX_TPL" > "$NGINX_OUT"

# ---- one env file per service: /run/aio/<service>.env ----
mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

write_env mongo "$TZV" "MONGO_CACHE_GB=${MONGO_CACHE_GB:-0.5}"

# From upstream's rocketchat-compose, with MongoDB on 127.0.0.1.
write_env rocketchat "$TZV" \
  "ROOT_URL=$PUBLIC_URL" \
  "PORT=3000" \
  "BIND_IP=127.0.0.1" \
  "DEPLOY_METHOD=docker" \
  "MONGO_URL=mongodb://127.0.0.1:27017/rocketchat?replicaSet=rs0" \
  "ADMIN_USERNAME=$ADMIN_USER" \
  "ADMIN_PASS=$ADMIN_PASSWORD" \
  "ADMIN_NAME=${ADMIN_NAME:-Administrator}"

# ---- settings: the README variables: list (Apps/rocketchat/) ----
# Rocket.Chat reads these itself; OVERWRITE_SETTING_<id> sets any admin
# setting on every start, and blank ones were dropped above.
pass_env rocketchat 'ADMIN_EMAIL|ADMIN_EMAIL_VERIFIED|OVERWRITE_SETTING_[A-Za-z0-9_]+|MAIL_URL|REG_TOKEN|TEST_MODE|NODE_OPTIONS'

# Files in /data/state/overrides/<service>.env are appended last, so users can
# change any service setting without rebuilding the image.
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

[ -n "$(ls -A "$DATA/mongo" 2>/dev/null)" ] || log "first start: MongoDB and Rocket.Chat set themselves up now (2 to 4 minutes)"

exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
