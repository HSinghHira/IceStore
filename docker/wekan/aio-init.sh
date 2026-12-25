#!/bin/bash
# WeKan all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7817}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/mongo" "$DATA/files"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"


chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = mongo ]; then
    mkdir -p "$d/data/db"
    mountpoint -q "$d/data/db" || mount --bind "$DATA/mongo" "$d/data/db" 2>/dev/null \
      || log "WARNING: could not bind $DATA/mongo to $d/data/db"
  fi
  if [ "$name" = wekan ]; then
    mkdir -p "$d/data"
    mountpoint -q "$d/data" || mount --bind "$DATA/files" "$d/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/files to $d/data"
    own=$(awk -F: -v u='wekan' '$1==u||$3==u{print $3":"$4; exit}' "$d/etc/passwd" 2>/dev/null || true)
    [ -n "$own" ] && chown -R "$own" "$DATA/files" 2>/dev/null || true
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3000 27017 5432 6379 "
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

write_env wekan "$TZV" \
  "PORT=3000" \
  "ROOT_URL=${PUBLIC_URL}" \
  "MONGO_URL=mongodb://127.0.0.1:27017/wekan?directConnection=true" \
  "DEFAULT_METEOR_REACTIVITY_ORDER=polling" \
  "METEOR_REACTIVITY_ORDER=polling" \
  "DDP_TRANSPORT=sockjs" \
  "WRITABLE_PATH=/data" \
  "WITH_API=${WITH_API:-true}" \
  "CARDS_LOADING=auto" \
  "BIGEVENTS_PATTERN=NONE" \
  "BROWSER_POLICY_ENABLED=true"
pass_env wekan 'MAIL_URL|MAIL_FROM|RICHER_CARD_COMMENT_EDITOR|CARD_OPENED_WEBHOOK_ENABLED|ACCOUNTS_LOCKOUT_[A-Z_]+|OAUTH2_[A-Z_]+|LDAP_[A-Z_]+'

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
cred_note "Choose Register on the first visit; the first account is the admin."

log "starting mongo, wekan and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
