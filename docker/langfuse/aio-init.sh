#!/bin/bash
# Langfuse all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7806}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7806, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/redis" "$DATA/clickhouse" "$DATA/clickhouse-logs" "$DATA/s3"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret NEXTAUTH_SECRET 32
ensure_secret SALT 32
ensure_secret ENCRYPTION_KEY 32
ensure_secret CH_PASSWORD 24
ensure_secret S3_SECRET 24
ensure_secret ADMIN_PASS 12
ensure_secret LF_PUBLIC_KEY 16 pk-lf-
ensure_secret LF_SECRET_KEY 16 sk-lf-
DB_PASSWORD=$(secret DB_PASSWORD)
NEXTAUTH_SECRET=$(secret NEXTAUTH_SECRET)
SALT=$(secret SALT)
ENCRYPTION_KEY=$(secret ENCRYPTION_KEY)
CH_PASSWORD=$(secret CH_PASSWORD)
S3_SECRET=$(secret S3_SECRET)
ADMIN_PASS=$(secret ADMIN_PASS)
LF_PUBLIC_KEY=$(secret LF_PUBLIC_KEY)
LF_SECRET_KEY=$(secret LF_SECRET_KEY)

ADMIN_EMAIL_V=${ADMIN_EMAIL:-admin@example.com}
S3_KEY=langfuse
S3_BUCKET=lf-media
# The bucket job reads the S3 key from here.
mkdir -p "$RUN"; (umask 077; printf 'S3_KEY=%s\nS3_SECRET=%s\nS3_BUCKET=%s\n' "$S3_KEY" "$(secret S3_SECRET)" "$S3_BUCKET" > "$RUN/s3.env")

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = clickhouse ]; then
    mkdir -p "$d/var/lib/clickhouse"
    mountpoint -q "$d/var/lib/clickhouse" || mount --bind "$DATA/clickhouse" "$d/var/lib/clickhouse" 2>/dev/null \
      || log "WARNING: could not bind $DATA/clickhouse to $d/var/lib/clickhouse"
    mkdir -p "$d/var/log/clickhouse-server"
    mountpoint -q "$d/var/log/clickhouse-server" || mount --bind "$DATA/clickhouse-logs" "$d/var/log/clickhouse-server" 2>/dev/null \
      || log "WARNING: could not bind $DATA/clickhouse-logs to $d/var/log/clickhouse-server"
  fi
  if [ "$name" = rustfs ]; then
    mkdir -p "$d/data"
    mountpoint -q "$d/data" || mount --bind "$DATA/s3" "$d/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/s3 to $d/data"
    own=$(awk -F: -v u='rustfs' '$1==u||$3==u{print $3":"$4; exit}' "$d/etc/passwd" 2>/dev/null || true)
    [ -n "$own" ] && chown -R "$own" "$DATA/s3" 2>/dev/null || true
  fi
  if [ "$name" = web ]; then
    # The Langfuse images ship an empty regular file as /dev/null, so
    # "> /dev/null" fails for their non-root user; make the real device.
    if [ ! -c "$d/dev/null" ]; then rm -f "$d/dev/null"; mknod -m 666 "$d/dev/null" c 1 3; fi
  fi
  if [ "$name" = worker ]; then
    # The Langfuse images ship an empty regular file as /dev/null, so
    # "> /dev/null" fails for their non-root user; make the real device.
    if [ ! -c "$d/dev/null" ]; then rm -f "$d/dev/null"; mknod -m 666 "$d/dev/null" c 1 3; fi
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3000 3030 5432 6379 8123 9000 9009 9100 5432 6379 "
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
  "CLICKHOUSE_DB=default" \
  "CLICKHOUSE_USER=clickhouse" \
  "CLICKHOUSE_PASSWORD=${CH_PASSWORD}" \
  "CLICKHOUSE_SKIP_USER_SETUP=0"
printf '%s\n' '/entrypoint.sh' > "$RUN/clickhouse.argv"

write_env rustfs "$TZV" \
  "RUSTFS_ACCESS_KEY=${S3_KEY}" \
  "RUSTFS_SECRET_KEY=${S3_SECRET}" \
  "RUSTFS_VOLUMES=/data" \
  "RUSTFS_ADDRESS=127.0.0.1:9100" \
  "RUSTFS_CONSOLE_ENABLE=false"

write_env web "$TZV" \
  "HOSTNAME=127.0.0.1" \
  "PORT=3000" \
  "NEXTAUTH_URL=${PUBLIC_URL}" \
  "NEXTAUTH_SECRET=${NEXTAUTH_SECRET}" \
  "SALT=${SALT}" \
  "ENCRYPTION_KEY=${ENCRYPTION_KEY}" \
  "DATABASE_URL=postgresql://langfuse:${DB_PASSWORD}@127.0.0.1:5432/langfuse" \
  "CLICKHOUSE_MIGRATION_URL=clickhouse://127.0.0.1:9000" \
  "CLICKHOUSE_URL=http://127.0.0.1:8123" \
  "CLICKHOUSE_USER=clickhouse" \
  "CLICKHOUSE_PASSWORD=${CH_PASSWORD}" \
  "CLICKHOUSE_CLUSTER_ENABLED=false" \
  "REDIS_HOST=127.0.0.1" \
  "REDIS_PORT=6379" \
  "LANGFUSE_S3_EVENT_UPLOAD_BUCKET=${S3_BUCKET}" \
  "LANGFUSE_S3_EVENT_UPLOAD_REGION=auto" \
  "LANGFUSE_S3_EVENT_UPLOAD_ACCESS_KEY_ID=${S3_KEY}" \
  "LANGFUSE_S3_EVENT_UPLOAD_SECRET_ACCESS_KEY=${S3_SECRET}" \
  "LANGFUSE_S3_EVENT_UPLOAD_ENDPOINT=http://127.0.0.1:9100" \
  "LANGFUSE_S3_EVENT_UPLOAD_FORCE_PATH_STYLE=true" \
  "LANGFUSE_S3_EVENT_UPLOAD_PREFIX=events/" \
  "LANGFUSE_S3_MEDIA_UPLOAD_BUCKET=${S3_BUCKET}" \
  "LANGFUSE_S3_MEDIA_UPLOAD_REGION=auto" \
  "LANGFUSE_S3_MEDIA_UPLOAD_ACCESS_KEY_ID=${S3_KEY}" \
  "LANGFUSE_S3_MEDIA_UPLOAD_SECRET_ACCESS_KEY=${S3_SECRET}" \
  "LANGFUSE_S3_MEDIA_UPLOAD_ENDPOINT=${PUBLIC_URL}" \
  "LANGFUSE_S3_MEDIA_UPLOAD_INTERNAL_ENDPOINT=http://127.0.0.1:9100" \
  "LANGFUSE_S3_MEDIA_UPLOAD_FORCE_PATH_STYLE=true" \
  "LANGFUSE_S3_MEDIA_UPLOAD_PREFIX=media/" \
  "LANGFUSE_INIT_ORG_ID=icestore" \
  "LANGFUSE_INIT_ORG_NAME=${LANGFUSE_INIT_ORG_NAME:-My organization}" \
  "LANGFUSE_INIT_PROJECT_ID=default" \
  "LANGFUSE_INIT_PROJECT_NAME=${LANGFUSE_INIT_PROJECT_NAME:-My project}" \
  "LANGFUSE_INIT_PROJECT_PUBLIC_KEY=${LF_PUBLIC_KEY}" \
  "LANGFUSE_INIT_PROJECT_SECRET_KEY=${LF_SECRET_KEY}" \
  "LANGFUSE_INIT_USER_EMAIL=${ADMIN_EMAIL_V}" \
  "LANGFUSE_INIT_USER_NAME=Admin" \
  "LANGFUSE_INIT_USER_PASSWORD=${ADMIN_PASS}"
pass_env web 'AUTH_[A-Z0-9_]+|SMTP_CONNECTION_URL|EMAIL_FROM_ADDRESS|TELEMETRY_ENABLED|LANGFUSE_ENABLE_EXPERIMENTAL_FEATURES|LANGFUSE_LOG_LEVEL|LANGFUSE_DEFAULT_ORG_[A-Z_]+'

write_env worker "$TZV" \
  "HOSTNAME=127.0.0.1" \
  "PORT=3030" \
  "NEXTAUTH_URL=${PUBLIC_URL}" \
  "SALT=${SALT}" \
  "ENCRYPTION_KEY=${ENCRYPTION_KEY}" \
  "DATABASE_URL=postgresql://langfuse:${DB_PASSWORD}@127.0.0.1:5432/langfuse" \
  "CLICKHOUSE_MIGRATION_URL=clickhouse://127.0.0.1:9000" \
  "CLICKHOUSE_URL=http://127.0.0.1:8123" \
  "CLICKHOUSE_USER=clickhouse" \
  "CLICKHOUSE_PASSWORD=${CH_PASSWORD}" \
  "CLICKHOUSE_CLUSTER_ENABLED=false" \
  "REDIS_HOST=127.0.0.1" \
  "REDIS_PORT=6379" \
  "LANGFUSE_S3_EVENT_UPLOAD_BUCKET=${S3_BUCKET}" \
  "LANGFUSE_S3_EVENT_UPLOAD_REGION=auto" \
  "LANGFUSE_S3_EVENT_UPLOAD_ACCESS_KEY_ID=${S3_KEY}" \
  "LANGFUSE_S3_EVENT_UPLOAD_SECRET_ACCESS_KEY=${S3_SECRET}" \
  "LANGFUSE_S3_EVENT_UPLOAD_ENDPOINT=http://127.0.0.1:9100" \
  "LANGFUSE_S3_EVENT_UPLOAD_FORCE_PATH_STYLE=true" \
  "LANGFUSE_S3_EVENT_UPLOAD_PREFIX=events/" \
  "LANGFUSE_S3_MEDIA_UPLOAD_BUCKET=${S3_BUCKET}" \
  "LANGFUSE_S3_MEDIA_UPLOAD_REGION=auto" \
  "LANGFUSE_S3_MEDIA_UPLOAD_ACCESS_KEY_ID=${S3_KEY}" \
  "LANGFUSE_S3_MEDIA_UPLOAD_SECRET_ACCESS_KEY=${S3_SECRET}" \
  "LANGFUSE_S3_MEDIA_UPLOAD_ENDPOINT=http://127.0.0.1:9100" \
  "LANGFUSE_S3_MEDIA_UPLOAD_FORCE_PATH_STYLE=true" \
  "LANGFUSE_S3_MEDIA_UPLOAD_PREFIX=media/"
pass_env worker 'SMTP_CONNECTION_URL|EMAIL_FROM_ADDRESS|TELEMETRY_ENABLED|LANGFUSE_ENABLE_EXPERIMENTAL_FEATURES|LANGFUSE_LOG_LEVEL'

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

pg_setup /usr/lib/postgresql/17/bin
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
fi
pg_start_local
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='langfuse'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE langfuse LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE langfuse PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='langfuse'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE langfuse OWNER langfuse;"
pg_stop_local

chown redis:redis "$DATA/redis"

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "Email" "$ADMIN_EMAIL_V"
cred_add "Password" "$ADMIN_PASS"
cred_add "Public key" "$LF_PUBLIC_KEY"
cred_add "Secret key" "$LF_SECRET_KEY"
cred_note "The first start takes a few minutes while the databases are set up."

log "starting PostgreSQL, Redis, clickhouse, rustfs, web, worker and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
