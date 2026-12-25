#!/bin/bash
# SparkyFitness all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7803}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7803, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/uploads" "$DATA/backup"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret APP_DB_PASSWORD 24
ensure_secret API_ENC_KEY 32
ensure_secret AUTH_SECRET 32
DB_PASSWORD=$(secret DB_PASSWORD)
APP_DB_PASSWORD=$(secret APP_DB_PASSWORD)
API_ENC_KEY=$(secret API_ENC_KEY)
AUTH_SECRET=$(secret AUTH_SECRET)

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = server ]; then
    mkdir -p "$d/app/SparkyFitnessServer/uploads"
    mountpoint -q "$d/app/SparkyFitnessServer/uploads" || mount --bind "$DATA/uploads" "$d/app/SparkyFitnessServer/uploads" 2>/dev/null \
      || log "WARNING: could not bind $DATA/uploads to $d/app/SparkyFitnessServer/uploads"
    mkdir -p "$d/app/SparkyFitnessServer/backup"
    mountpoint -q "$d/app/SparkyFitnessServer/backup" || mount --bind "$DATA/backup" "$d/app/SparkyFitnessServer/backup" 2>/dev/null \
      || log "WARNING: could not bind $DATA/backup to $d/app/SparkyFitnessServer/backup"
  fi
  if [ "$name" = frontend ]; then
    # Upstream's template also listens on [::]; the gateway only needs IPv4.
    sed -i '/listen \[::\]:/d' "$d/etc/nginx/templates/default.conf.template"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 8081 3010 5432 6379 "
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

write_env server "$TZV" \
  "SPARKY_FITNESS_DB_HOST=127.0.0.1" \
  "SPARKY_FITNESS_DB_PORT=5432" \
  "SPARKY_FITNESS_DB_NAME=sparkyfitness" \
  "SPARKY_FITNESS_DB_USER=sparkyfitness" \
  "SPARKY_FITNESS_DB_PASSWORD=${DB_PASSWORD}" \
  "SPARKY_FITNESS_APP_DB_USER=sparky_app" \
  "SPARKY_FITNESS_APP_DB_PASSWORD=${APP_DB_PASSWORD}" \
  "SPARKY_FITNESS_FRONTEND_URL=${PUBLIC_URL}" \
  "SPARKY_FITNESS_API_ENCRYPTION_KEY=${API_ENC_KEY}" \
  "BETTER_AUTH_SECRET=${AUTH_SECRET}" \
  "NODE_ENV=production" \
  "SPARKY_FITNESS_SERVER_PORT=3010" \
  "SPARKY_FITNESS_ADMIN_EMAIL=${ADMIN_EMAIL:-}" \
  "SPARKY_FITNESS_DISABLE_SIGNUP=${SPARKY_FITNESS_DISABLE_SIGNUP:-false}" \
  "SPARKY_FITNESS_LOG_LEVEL=${SPARKY_FITNESS_LOG_LEVEL:-ERROR}" \
  "SPARKY_FITNESS_TRUSTED_PROXY_HOPS=2"
pass_env server 'SPARKY_FITNESS_EMAIL_[A-Z_]+|SPARKY_FITNESS_OIDC_[A-Z_]+|SPARKY_FITNESS_(FORCE|DISABLE)_[A-Z_]+_LOGIN|ALLOW_PRIVATE_NETWORK_[A-Z_]+'

write_env frontend "$TZV" \
  "SPARKY_FITNESS_FRONTEND_URL=${PUBLIC_URL}" \
  "SPARKY_FITNESS_SERVER_HOST=127.0.0.1" \
  "SPARKY_FITNESS_SERVER_PORT=3010" \
  "NGINX_LISTEN_PORT=8081" \
  "NGINX_RESOLVER=127.0.0.1" \
  "NGINX_ACCESS_LOG=off" \
  "NGINX_ERROR_LOG=/dev/stderr"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Sign up on the first visit."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

pg_setup /usr/lib/postgresql/18/bin
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
fi
pg_start_local
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='sparkyfitness'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE sparkyfitness LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE sparkyfitness PASSWORD '${DB_PASSWORD}';" -c "ALTER ROLE sparkyfitness SUPERUSER;"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='sparkyfitness'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE sparkyfitness OWNER sparkyfitness;"
pg_stop_local

log "starting PostgreSQL, server, frontend and the gateway"
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
