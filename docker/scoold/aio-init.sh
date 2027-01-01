#!/bin/bash
# Scoold all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7829}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7829, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/para-conf" "$DATA/para-data" "$DATA/para-lib" "$DATA/scoold-conf" "$DATA/para-conf"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"


mkdir -p "$DATA/para-conf" "$DATA/scoold-conf" "$DATA/para-data" "$DATA/para-lib"
touch "$DATA/para-conf/application.conf" "$DATA/scoold-conf/application.conf"
ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
# Every SCOOLD_X_Y setting becomes -Dscoold.x_y for Scoold. Without a mail
# server, new accounts are active at once (SCOOLD_ALLOW_UNVERIFIED_EMAILS).
: "${SCOOLD_ALLOW_UNVERIFIED_EMAILS:=true}"
export SCOOLD_ALLOW_UNVERIFIED_EMAILS
SCOOLD_OPTS=""
for v in $(compgen -e | grep '^SCOOLD_' || true); do
  [ -n "${!v}" ] || continue
  k=$(printf '%s' "${v#SCOOLD_}" | tr 'A-Z' 'a-z')
  case "${!v}" in *" "*) log "skipping $v: spaces are not allowed"; continue ;; esac
  SCOOLD_OPTS="$SCOOLD_OPTS -Dscoold.$k=${!v}"
done

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = para ]; then
    mkdir -p "$d/para/conf"
    mountpoint -q "$d/para/conf" || mount --bind "$DATA/para-conf" "$d/para/conf" 2>/dev/null \
      || log "WARNING: could not bind $DATA/para-conf to $d/para/conf"
    mkdir -p "$d/para/data"
    mountpoint -q "$d/para/data" || mount --bind "$DATA/para-data" "$d/para/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/para-data to $d/para/data"
    mkdir -p "$d/para/lib"
    mountpoint -q "$d/para/lib" || mount --bind "$DATA/para-lib" "$d/para/lib" 2>/dev/null \
      || log "WARNING: could not bind $DATA/para-lib to $d/para/lib"
  fi
  if [ "$name" = scoold ]; then
    mkdir -p "$d/scoold/conf"
    mountpoint -q "$d/scoold/conf" || mount --bind "$DATA/scoold-conf" "$d/scoold/conf" 2>/dev/null \
      || log "WARNING: could not bind $DATA/scoold-conf to $d/scoold/conf"
    mkdir -p "$d/scoold/paraconf"
    mountpoint -q "$d/scoold/paraconf" || mount --bind "$DATA/para-conf" "$d/scoold/paraconf" 2>/dev/null \
      || log "WARNING: could not bind $DATA/para-conf to $d/scoold/paraconf"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 8000 8081 5432 6379 "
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

write_env para "$TZV" \
  "JAVA_OPTS=-Dconfig.file=/para/conf/application.conf -Dloader.path=/para/lib -Dserver.port=8081 -Dpara.port=8081 -Dserver.address=127.0.0.1"

write_env scoold "$TZV" \
  "BOOT_SLEEP=0" \
  "JAVA_OPTS=-Dconfig.file=/scoold/conf/application.conf -Dscoold.autoinit.para_config_file=/scoold/paraconf/application.conf -Dscoold.para_endpoint=http://127.0.0.1:8081 -Dscoold.env=production -Dscoold.port=8000 -Dserver.port=8000 -Dserver.address=127.0.0.1 -Dscoold.host_url=${PUBLIC_URL} -Dscoold.admins=${ADMIN_EMAIL}${SCOOLD_OPTS}"
pass_env scoold 'SCOOLD_[A-Z_]+'

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "Admin email" "$ADMIN_EMAIL"
cred_note "Sign up with the ADMIN_EMAIL address; that account is the admin."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi


log "starting para, scoold and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
