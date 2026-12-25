#!/bin/bash
# ToolJet all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7819}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7819, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret LOCKBOX_MASTER_KEY 32
ensure_secret SECRET_KEY_BASE 64
ensure_secret PGRST_JWT_SECRET 32
DB_PASSWORD=$(secret DB_PASSWORD)
LOCKBOX_MASTER_KEY=$(secret LOCKBOX_MASTER_KEY)
SECRET_KEY_BASE=$(secret SECRET_KEY_BASE)
PGRST_JWT_SECRET=$(secret PGRST_JWT_SECRET)

chroot_extra() {
  local d=$1 name=$2 own
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3000 3001 5432 6379 5432 6379 "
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

write_env postgrest "$TZV" \
  "PGRST_DB_URI=postgres://tooljet_production:${DB_PASSWORD}@127.0.0.1:5432/tooljet_db" \
  "PGRST_DB_PRE_CONFIG=postgrest.pre_config" \
  "PGRST_SERVER_PORT=3001" \
  "PGRST_SERVER_HOST=127.0.0.1" \
  "PGRST_JWT_SECRET=${PGRST_JWT_SECRET}"
printf '%s\n' '/bin/postgrest' > "$RUN/postgrest.argv"

write_env tooljet "$TZV" \
  "HOME=/home/appuser" \
  "NODE_ENV=production" \
  "SERVE_CLIENT=true" \
  "PORT=3000" \
  "LISTEN_ADDR=127.0.0.1" \
  "TOOLJET_HOST=${PUBLIC_URL}" \
  "LOCKBOX_MASTER_KEY=${LOCKBOX_MASTER_KEY}" \
  "SECRET_KEY_BASE=${SECRET_KEY_BASE}" \
  "PG_HOST=127.0.0.1" \
  "PG_PORT=5432" \
  "PG_DB=tooljet_production" \
  "PG_USER=tooljet_production" \
  "PG_PASS=${DB_PASSWORD}" \
  "TOOLJET_DB=tooljet_db" \
  "TOOLJET_DB_HOST=127.0.0.1" \
  "TOOLJET_DB_USER=tooljet_production" \
  "TOOLJET_DB_PASS=${DB_PASSWORD}" \
  "PGRST_HOST=127.0.0.1:3001" \
  "PGRST_JWT_SECRET=${PGRST_JWT_SECRET}" \
  "PGRST_DB_PRE_CONFIG=postgrest.pre_config" \
  "DEPLOYMENT_PLATFORM=docker"
pass_env tooljet 'DISABLE_SIGNUPS|USER_SESSION_EXPIRY|DEFAULT_FROM_EMAIL|SMTP_[A-Z]+|SSO_[A-Z0-9_]+|ENABLE_MULTIPLAYER_EDITING|CHECK_FOR_UPDATES'
printf '%s\n' '/usr/bin/tini' '-g' '--' './server/entrypoint.sh' 'npm' 'run' 'start:prod' > "$RUN/tooljet.argv"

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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='tooljet_production'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE tooljet_production LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE tooljet_production PASSWORD '${DB_PASSWORD}';" -c "ALTER ROLE tooljet_production SUPERUSER;"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='tooljet_production'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE tooljet_production OWNER tooljet_production;"
pg_stop_local

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Make your account on the first visit; the first account is the admin."

log "starting PostgreSQL, postgrest, tooljet and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
