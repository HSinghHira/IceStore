#!/bin/bash
# Ziit all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7798}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_KEY 32
DB_PASSWORD=$(secret DB_PASSWORD)
ADMIN_KEY=$(secret ADMIN_KEY)

ensure_b64 PASETO_RAW 32
PASETO_KEY="k4.local.$(secret PASETO_RAW)"
ADMIN_KEY_V=${ZIIT_ADMIN_KEY:-$ADMIN_KEY}

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = postgres ]; then
    mkdir -p "$d/var/lib/postgresql/data"
    mountpoint -q "$d/var/lib/postgresql/data" || mount --bind "$DATA/postgres" "$d/var/lib/postgresql/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/postgres to $d/var/lib/postgresql/data"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
# The app always marks its session cookie Secure; over plain http a
# browser on another device drops such cookies, so the gateway takes
# the flag off unless PUBLIC_URL is https.
COOKIE_FLAGS=""
case $PUBLIC_URL in http://*) COOKIE_FLAGS="proxy_cookie_flags ~ nosecure;" ;; esac
INTERNAL_PORTS=" 3000 5432 5432 6379 "
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != "$GATEWAY_PORT" ]; then
  case "$INTERNAL_PORTS" in
    *" $PUBLIC_PORT "*) ;;
    *) EXTRA_LISTEN="listen $PUBLIC_PORT;" ;;
  esac
fi
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" -e "s/@COOKIE_FLAGS@/$COOKIE_FLAGS/g" "$NGINX_TPL" > "$NGINX_OUT"

mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

write_env postgres "$TZV" \
  "POSTGRES_USER=postgres" \
  "POSTGRES_PASSWORD=${DB_PASSWORD}" \
  "POSTGRES_DB=ziit" \
  "PGDATA=/var/lib/postgresql/data/pgdata" \
  "TS_TUNE_MAX_CONNS=50"
printf '%s\n' 'docker-entrypoint.sh' 'postgres' '-c' 'listen_addresses=127.0.0.1' > "$RUN/postgres.argv"

write_env ziit "$TZV" \
  "HOST=127.0.0.1" \
  "PORT=3000" \
  "ZIIT_DATABASE_URL=postgresql://postgres:${DB_PASSWORD}@127.0.0.1:5432/ziit" \
  "ZIIT_PASETO_KEY=${PASETO_KEY}" \
  "ZIIT_ADMIN_KEY=${ADMIN_KEY_V}" \
  "ZIIT_BASE_URL=${PUBLIC_URL}" \
  "ZIIT_DISABLE_REGISTRATION=${ZIIT_DISABLE_REGISTRATION:-false}" \
  "ZIIT_TRUST_PROXY=${ZIIT_TRUST_PROXY:-1}"
pass_env ziit 'ZIIT_GITHUB_[A-Z_]+|ZIIT_EPILOGUE_[A-Z_]+'

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "Admin dashboard password" "$ADMIN_KEY_V"
cred_note "Make your account on the first visit."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

log "starting postgres, ziit and the gateway"
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
