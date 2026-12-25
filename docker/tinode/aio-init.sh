#!/bin/bash
# Tinode all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7804}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/uploads"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)

ensure_b64 TOKEN_KEY 32
ensure_b64 UID_KEY 16
TOKEN_KEY=$(secret TOKEN_KEY)
UID_KEY=$(secret UID_KEY)

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = tinode ]; then
    mkdir -p "$d/opt/tinode/uploads"
    mountpoint -q "$d/opt/tinode/uploads" || mount --bind "$DATA/uploads" "$d/opt/tinode/uploads" 2>/dev/null \
      || log "WARNING: could not bind $DATA/uploads to $d/opt/tinode/uploads"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 6060 16060 12000 5432 6379 "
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

write_env tinode "$TZV" \
  "POSTGRES_DSN=postgresql://tinodeadm:${DB_PASSWORD}@127.0.0.1:5432/tinode?sslmode=disable&connect_timeout=10" \
  "AUTH_TOKEN_KEY=${TOKEN_KEY}" \
  "UID_ENCRYPTION_KEY=${UID_KEY}" \
  "SAMPLE_DATA=" \
  "UPGRADE_DB=true" \
  "SMTP_HOST_URL=${SMTP_HOST_URL:-$PUBLIC_URL}" \
  "DEFAULT_COUNTRY_CODE=${DEFAULT_COUNTRY_CODE:-US}"
pass_env tinode 'SMTP_(SERVER|PORT|SENDER|LOGIN|PASSWORD|AUTH_MECHANISM|HELO_HOST|DOMAINS)|ICE_SERVERS_FILE|TNPG_[A-Z_]+|FCM_[A-Z_]+'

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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='tinodeadm'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE tinodeadm LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE tinodeadm PASSWORD '${DB_PASSWORD}';" -c "ALTER ROLE tinodeadm SUPERUSER;"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='tinodeadm'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE tinodeadm OWNER tinodeadm;"
pg_stop_local

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Press Sign up on the first visit."

log "starting PostgreSQL, tinode and the gateway"
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
