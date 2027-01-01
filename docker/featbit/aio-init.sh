#!/bin/bash
# FeatBit all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7824}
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
ensure_secret JWT_KEY 48
ensure_secret ADMIN_PASSWORD 12
DB_PASSWORD=$(secret DB_PASSWORD)
JWT_KEY=$(secret JWT_KEY)
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)

# The web app reads its addresses from env.js; follow the browser's address.
FEATBIT_VERSION=$(cat /tmp/featbit-version 2>/dev/null || true)
[ -d /opt/featbit-ui/assets ] && cat > /opt/featbit-ui/assets/env.js <<JS
window.env = {
  API_URL: window.location.origin,
  DEMO_URL: "https://featbit-samples.vercel.app",
  EVALUATION_URL: window.location.origin + "/eval",
  BASE_HREF: "",
  DISPLAY_API_URL: "",
  DISPLAY_EVALUATION_URL: "",
  HOSTING_MODE: "",
  VERSION: "$FEATBIT_VERSION"
};
JS

chroot_extra() {
  local d=$1 name=$2 own
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 5000 5100 5432 6379 "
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
  "ASPNETCORE_URLS=http://127.0.0.1:5000" \
  "DbProvider=Postgres" \
  "MqProvider=Postgres" \
  "CacheProvider=None" \
  "Postgres__ConnectionString=Host=127.0.0.1;Port=5432;Username=featbit;Password=${DB_PASSWORD};Database=featbit" \
  "Jwt__Algorithm=HS256" \
  "Jwt__Key=${JWT_KEY}"
pass_env api 'LOGGING__[A-Z_]+'

write_env eval "$TZV" \
  "ASPNETCORE_URLS=http://127.0.0.1:5100" \
  "DbProvider=Postgres" \
  "MqProvider=Postgres" \
  "CacheProvider=None" \
  "Postgres__ConnectionString=Host=127.0.0.1;Port=5432;Username=featbit;Password=${DB_PASSWORD};Database=featbit"
pass_env eval 'LOGGING__[A-Z_]+'

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "Email" "test@featbit.com"
cred_add "Password" "$ADMIN_PASSWORD"

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

pg_setup /usr/lib/postgresql/17/bin
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
fi
pg_start_local
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='featbit'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE featbit LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE featbit PASSWORD '${DB_PASSWORD}';" -c "ALTER ROLE featbit SUPERUSER;"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='featbit'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE featbit OWNER featbit;"
# upstream's SQL scripts, oldest first; each runs once
pg_psql -d featbit -c "CREATE TABLE IF NOT EXISTS icestore_sql_applied (name text PRIMARY KEY, applied_at timestamptz DEFAULT now());"
for f in $(ls /opt/featbit-sql/*.sql | sort -V); do
  n=$(basename "$f")
  pg_psql -d featbit -tAc "SELECT 1 FROM icestore_sql_applied WHERE name='$n'" | grep -q 1 && continue
  log "applying $n"
  pg_psql -d featbit -f "$f"
  pg_psql -d featbit -c "INSERT INTO icestore_sql_applied (name) VALUES ('$n');"
done
# upstream seeds test@featbit.com with the password 123456; give it this
# install's password while it still has that one
SEED_HASH='AQAAAAEAACcQAAAAELDHEjCrDQrmnAXU5C//mOLvUBJ7lnVFEMMFxNMDIIrF7xK8JDQKUifU3HH4gexNAQ=='
salt=$(openssl rand -hex 16)
key=$(openssl kdf -keylen 32 -kdfopt digest:SHA256 -kdfopt "pass:$ADMIN_PASSWORD" -kdfopt "hexsalt:$salt" -kdfopt iter:10000 PBKDF2 | tr -d ':\n')
hash=$(perl -e 'print pack("H*", $ARGV[0])' "01000000010000271000000010$salt$key" | base64 -w0)
pg_psql -d featbit -c "UPDATE users SET password='$hash' WHERE email='test@featbit.com' AND password='$SEED_HASH';"
pg_stop_local


log "starting PostgreSQL, api, eval and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
