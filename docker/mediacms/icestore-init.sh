#!/bin/bash
# IceStore start script for MediaCMS. Runs as root, once per start:
#
#   - /data/secrets.env: SECRET_KEY and the database password, made on first
#     start. A SECRET_KEY set in the app settings wins.
#   - ADMIN_PASSWORD: blank means the one in /data/.admin_password, made on
#     first start. MediaCMS makes the admin only on the first start; later
#     changes are made in MediaCMS.
#   - PUBLIC_URL becomes FRONTEND_HOST (links in emails, feeds and shares).
#     While it still has [ZIMAOS-IP-ADDRESS], http://localhost:7175 is used
#     and the log says what to set.
#   - POSTGRES_*, REDIS_LOCATION: the PostgreSQL and Redis inside this
#     container (data in /data/postgres and /data/redis).
#   - Every other blank variable is dropped, so MediaCMS uses its default.
#   - first start: initdb and the mediacms database and role.
#
# Then upstream's entrypoint runs, with handoff.sh as its command.
set -euo pipefail

DATA=${ICESTORE_DATA:-/data}
SECRETS=$DATA/secrets.env
PASS_FILE=$DATA/.admin_password
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

mkdir -p "$DATA/postgres" "$DATA/redis"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret SECRET_KEY 32
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the secrets (is openssl missing?)"; exit 1; }
[ -n "${SECRET_KEY:-}" ] || SECRET_KEY=$(secret SECRET_KEY)
export SECRET_KEY

# ---- first admin ----
[ -n "${ADMIN_USER:-}" ] || ADMIN_USER=admin
[ -n "${ADMIN_EMAIL:-}" ] || ADMIN_EMAIL=admin@example.com
PASSWORD_SET=
if [ -n "${ADMIN_PASSWORD:-}" ]; then
  PASSWORD_SET=1
elif [ -s "$PASS_FILE" ]; then
  ADMIN_PASSWORD=$(cat "$PASS_FILE")
else
  openssl rand -hex 12 > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  ADMIN_PASSWORD=$(cat "$PASS_FILE")
  log "first start: made the admin password in /data/.admin_password."
fi
export ADMIN_USER ADMIN_EMAIL ADMIN_PASSWORD

# ---- PUBLIC_URL ----
PUBLIC_URL=${PUBLIC_URL:-}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  ""|*"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is not set yet: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7175. Until then links in emails and shares point at localhost."
    PUBLIC_URL=http://localhost:7175 ;;
esac
export FRONTEND_HOST=$PUBLIC_URL
[ -n "${TIME_ZONE:-}" ] || { [ -z "${TZ:-}" ] || export TIME_ZONE=$TZ; }

# ---- the database and queue inside this container ----
export POSTGRES_HOST=127.0.0.1 POSTGRES_PORT=5432 POSTGRES_USER=mediacms
export POSTGRES_PASSWORD="$DB_PASSWORD" POSTGRES_NAME=mediacms
export REDIS_LOCATION=redis://127.0.0.1:6379/1
# Upstream's image runs every part in this one container.
export ENABLE_UWSGI=yes ENABLE_NGINX=yes ENABLE_CELERY_BEAT=yes \
       ENABLE_CELERY_SHORT=yes ENABLE_CELERY_LONG=yes ENABLE_MIGRATIONS=yes

# ---- every other blank variable: MediaCMS's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: FRONTEND_HOST=$FRONTEND_HOST TIME_ZONE=${TIME_ZONE:-default}"
  exit 0
fi

mkdir -p /run/icestore
chown -R redis:redis "$DATA/redis"

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE mediacms LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE mediacms OWNER mediacms;"
  pg_stop_local
fi
# Keep the mediacms role's password the same as /data/secrets.env.
pg_start_local
pg_psql -c "ALTER ROLE mediacms PASSWORD '${DB_PASSWORD}';"
pg_stop_local

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "$FRONTEND_HOST")"
cred_add USERNAME "$ADMIN_USER"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$ADMIN_PASSWORD"
  cred_note "Also saved in /DATA/AppData/mediacms/data/.admin_password"
fi
cred_note "The admin is made on the first start only; change the password in MediaCMS after."

cd /home/mediacms.io/mediacms
exec ./deploy/docker/entrypoint.sh /usr/local/bin/icestore-handoff
