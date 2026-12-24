#!/bin/bash
# Plane for IceStore: first-start setup, then supervisord.
#   /data/secrets.env   per-install secrets (made once, keep this file)
#   /data/postgres      PostgreSQL 17      /data/valkey   Valkey (cache and job queue)
#   /data/rustfs        uploaded files     /data/logs     RustFS log files
set -eu
DATA=/data
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/valkey" "$DATA/rustfs" "$DATA/logs"

# ---- secrets, made once per install ----
SECRETS=$DATA/secrets.env
touch "$SECRETS"; chmod 600 "$SECRETS"
ensure_secret PLANE_DB_PASSWORD 24
ensure_secret PLANE_VALKEY_PASSWORD 24
ensure_secret PLANE_SECRET_KEY 32
ensure_secret PLANE_LIVE_SECRET_KEY 32
ensure_secret PLANE_STORAGE_KEY 16
ensure_secret PLANE_STORAGE_SECRET 32

# Blank settings (ZimaOS passes them as empty strings) keep the defaults.
for name in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$name"
done

DB_PASSWORD=$(secret PLANE_DB_PASSWORD)
export VALKEY_PASSWORD=$(secret PLANE_VALKEY_PASSWORD)

# ---- address people open Plane at ----
PUBLIC_URL=${PUBLIC_URL:-http://localhost:7789}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*)
    log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7789, in the app settings, or signing in will not work."
    ;;
esac
case $PUBLIC_URL in
  https://*) APP_PROTOCOL=https ;;
  *) APP_PROTOCOL=http ;;
esac
host=${PUBLIC_URL#*://}; host=${host%%/*}

# ---- Plane's settings (what upstream's start.sh writes to plane.env) ----
export APP_PROTOCOL DOMAIN_NAME=$host APP_DOMAIN=$host
export WEB_URL=$PUBLIC_URL
export CORS_ALLOWED_ORIGINS="http://$host,https://$host"
export SITE_ADDRESS=:8080
export API_BASE_URL=http://127.0.0.1:3004
export DEBUG=0 CERT_EMAIL= CERT_ACME_DNS=
export CERT_ACME_CA=https://acme-v02.api.letsencrypt.org/directory
export DATABASE_URL="postgresql://plane:${DB_PASSWORD}@127.0.0.1:5432/plane"
export REDIS_URL="redis://:${VALKEY_PASSWORD}@127.0.0.1:6379/0"
# Celery's job queue on Valkey instead of RabbitMQ.
export AMQP_URL="redis://:${VALKEY_PASSWORD}@127.0.0.1:6379/1"
export SECRET_KEY=$(secret PLANE_SECRET_KEY)
export LIVE_SERVER_SECRET_KEY=$(secret PLANE_LIVE_SECRET_KEY)
# S3 storage: RustFS inside, reached by browsers through Caddy at /uploads/.
export USE_MINIO=1 MINIO_ENDPOINT_SSL=0
[ "$APP_PROTOCOL" = https ] && MINIO_ENDPOINT_SSL=1
export AWS_REGION=us-east-1
export AWS_ACCESS_KEY_ID=$(secret PLANE_STORAGE_KEY)
export AWS_SECRET_ACCESS_KEY=$(secret PLANE_STORAGE_SECRET)
export AWS_S3_ENDPOINT_URL=http://127.0.0.1:9000
export AWS_S3_BUCKET_NAME=uploads BUCKET_NAME=uploads
export APP_RELEASE=v1.5.3

# ---- optional settings (README variables), upstream defaults ----
export FILE_SIZE_LIMIT=${FILE_SIZE_LIMIT:-5242880}
export GUNICORN_WORKERS=${GUNICORN_WORKERS:-1}
export API_KEY_RATE_LIMIT=${API_KEY_RATE_LIMIT:-60/minute}
export AUTHENTICATION_RATE_LIMIT=${AUTHENTICATION_RATE_LIMIT:-10/minute}
export WEBHOOK_ALLOWED_IPS=${WEBHOOK_ALLOWED_IPS:-}
export WEBHOOK_ALLOWED_HOSTS=${WEBHOOK_ALLOWED_HOSTS:-}
export TRUSTED_PROXIES=${TRUSTED_PROXIES:-0.0.0.0/0}

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  env | grep -E '^(WEB_URL|DOMAIN_NAME|APP_PROTOCOL|CORS_ALLOWED_ORIGINS|MINIO_ENDPOINT_SSL|FILE_SIZE_LIMIT|GUNICORN_WORKERS)=' | sort
  exit 0
fi

# ---- PostgreSQL: first start makes the database ----
PGBIN=/usr/libexec/postgresql17
mkdir -p /run/postgresql
chown postgres:postgres /run/postgresql
chown -R postgres:postgres "$DATA/postgres"
chmod 700 "$DATA/postgres"
if [ ! -s "$DATA/postgres/PG_VERSION" ]; then
  log "first start: creating the database"
  su-exec postgres "$PGBIN/initdb" -D "$DATA/postgres" -U postgres -E UTF8 --auth-local=trust --auth-host=scram-sha-256 >/dev/null
  su-exec postgres "$PGBIN/pg_ctl" -D "$DATA/postgres" -o "-c listen_addresses='' -c unix_socket_directories=/run/postgresql" -w start >/dev/null
  su-exec postgres "$PGBIN/psql" -h /run/postgresql -v ON_ERROR_STOP=1 -q -v pw="$DB_PASSWORD" <<'SQL'
CREATE ROLE plane LOGIN PASSWORD :'pw';
CREATE DATABASE plane OWNER plane;
SQL
  su-exec postgres "$PGBIN/pg_ctl" -D "$DATA/postgres" -m fast -w stop >/dev/null
fi
chown -R valkey:valkey "$DATA/valkey" 2>/dev/null || true

# ---- CREDENTIALS banner ----
cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add ADMIN "$(cred_url "$PUBLIC_URL")/god-mode"
cred_note "Open the ADMIN address first and make the instance admin. The first person to open it becomes the admin."

log "starting PostgreSQL, Valkey, RustFS and Plane"
exec supervisord -c /etc/supervisor/icestore.conf
