#!/bin/bash
# Uptrace all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7835}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7835, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/redis" "$DATA/clickhouse" "$DATA/config"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret UPTRACE_SECRET 32
ensure_secret ADMIN_PASSWORD 16
ensure_secret CH_PASSWORD 24
ensure_secret USER_TOKEN 24
ensure_secret PROJECT_TOKEN 24
DB_PASSWORD=$(secret DB_PASSWORD)
UPTRACE_SECRET=$(secret UPTRACE_SECRET)
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
CH_PASSWORD=$(secret CH_PASSWORD)
USER_TOKEN=$(secret USER_TOKEN)
PROJECT_TOKEN=$(secret PROJECT_TOKEN)

mkdir -p "$DATA/clickhouse" "$DATA/config"
ADMIN_EMAIL=${ADMIN_EMAIL:-admin@uptrace.local}
DSN="${PUBLIC_URL%%://*}://${PROJECT_TOKEN}@${hostport}?grpc=7836"
if [ -n "${SMTP_HOST:-}" ]; then SMTP_ON=true; else SMTP_ON=false; fi
# Uptrace reads only its config file; write it from the settings each start.
cat > "$DATA/config/config.yml" <<YML
service:
  env: hosted
  secret: "${UPTRACE_SECRET}"
site:
  url: "${PUBLIC_URL}"
  ingest_url: "${PUBLIC_URL}?grpc=7836"
listen:
  http:
    addr: "127.0.0.1:8081"
  grpc:
    addr: ":4317"
seed_data:
  update: true
  delete: false
  users:
    - key: admin
      name: Admin
      email: "${ADMIN_EMAIL}"
      password: "${ADMIN_PASSWORD}"
      email_confirmed: true
  user_tokens:
    - key: admin_token
      user_key: admin
      token: "${USER_TOKEN}"
  orgs:
    - key: org1
      name: My organization
  org_users:
    - key: org_admin
      org_key: org1
      user_key: admin
      role: owner
  projects:
    - key: project1
      name: My project
      org_key: org1
  project_tokens:
    - key: project1_token
      project_key: project1
      token: "${PROJECT_TOKEN}"
  project_users:
    - key: project1_admin
      project_key: project1
      org_user_key: org_admin
      perm_level: admin
ch_cluster:
  cluster: uptrace1
  replicated: false
  distributed: false
  shards:
    - replicas:
        - addr: 127.0.0.1:9000
          database: uptrace
          user: uptrace
          password: "${CH_PASSWORD}"
          dial_timeout: 3s
          write_timeout: 5s
          max_retries: 3
          max_execution_time: 15s
pg:
  addr: 127.0.0.1:5432
  user: uptrace
  password: "${DB_PASSWORD}"
  database: uptrace
redis_cache:
  addrs:
    1: 127.0.0.1:6379
certmagic:
  enabled: false
mailer:
  smtp:
    enabled: ${SMTP_ON}
    host: "${SMTP_HOST:-}"
    port: ${SMTP_PORT:-587}
    username: "${SMTP_USERNAME:-}"
    password: "${SMTP_PASSWORD:-}"
    from: "${SMTP_FROM:-uptrace@example.com}"
self_monitoring:
  dsn: ""
telegram:
  bot_token: "${TELEGRAM_BOT_TOKEN:-}"
logging:
  level: ${UPTRACE_LOG_LEVEL:-INFO}
license:
  key: "${UPTRACE_LICENSE_KEY:-}"
YML
chmod 600 "$DATA/config/config.yml"

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = clickhouse ]; then
    mkdir -p "$d/var/lib/clickhouse"
    mountpoint -q "$d/var/lib/clickhouse" || mount --bind "$DATA/clickhouse" "$d/var/lib/clickhouse" 2>/dev/null \
      || log "WARNING: could not bind $DATA/clickhouse to $d/var/lib/clickhouse"
  fi
  if [ "$name" = uptrace ]; then
    mkdir -p "$d/etc/uptrace"
    mountpoint -q "$d/etc/uptrace" || mount --bind "$DATA/config" "$d/etc/uptrace" 2>/dev/null \
      || log "WARNING: could not bind $DATA/config to $d/etc/uptrace"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 8081 8123 9000 9009 5432 6379 "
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

write_env clickhouse "$TZV" \
  "CLICKHOUSE_USER=uptrace" \
  "CLICKHOUSE_PASSWORD=${CH_PASSWORD}" \
  "CLICKHOUSE_DB=uptrace" \
  "CLICKHOUSE_DEFAULT_ACCESS_MANAGEMENT=1"

write_env uptrace "$TZV"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "Email" "$ADMIN_EMAIL"
cred_add "Password" "$ADMIN_PASSWORD"
cred_add "Project DSN" "$DSN"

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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='uptrace'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE uptrace LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE uptrace PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='uptrace'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE uptrace OWNER uptrace;"
# Uptrace sets deadlock_timeout in its sessions, which only a superuser may do by default.
pg_psql -c "GRANT SET ON PARAMETER deadlock_timeout TO uptrace;"
pg_stop_local

chown redis:redis "$DATA/redis"


log "starting PostgreSQL, Redis, clickhouse, uptrace and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
