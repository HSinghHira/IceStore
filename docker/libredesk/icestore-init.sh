#!/bin/bash
# IceStore start script for Libredesk. Runs as root, once per start:
#
#   - /data/secrets.env: the encryption key (exactly 32 characters) and the
#     database password, made on first start.
#   - LIBREDESK_SYSTEM_USER_PASSWORD: blank means the one in
#     /data/.admin_password, made on first start. Libredesk sets it on the
#     System user only when it installs its tables (the first start); later
#     changes are made in Libredesk.
#   - LIBREDESK_DB__*, LIBREDESK_REDIS__*: the PostgreSQL and Redis inside
#     this container. Uploads go to /data/uploads.
#   - PUBLIC_URL: copied into Libredesk's Root URL setting on every start
#     once it is a real address. While it is plain http, Libredesk's
#     sign-in cookie is allowed over http.
#   - Every other blank variable is dropped, so Libredesk uses its default.
#   - first start: initdb and the libredesk database and role.
#
# Then supervisord runs PostgreSQL, Redis and Libredesk (svc.sh).
set -euo pipefail

DATA=${ICESTORE_DATA:-/data}
SECRETS=$DATA/secrets.env
PASS_FILE=$DATA/.admin_password
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

mkdir -p "$DATA/postgres" "$DATA/redis" "$DATA/uploads"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret ENCRYPTION_KEY 16
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
ENCRYPTION_KEY=$(secret ENCRYPTION_KEY)
[ ${#ENCRYPTION_KEY} -eq 32 ] && [ -n "$DB_PASSWORD" ] || { log "could not make the secrets (is openssl missing?)"; exit 1; }
export DB_PASSWORD

# ---- first admin (the System user) ----
PASSWORD_SET=
if [ -n "${LIBREDESK_SYSTEM_USER_PASSWORD:-}" ]; then
  PASSWORD_SET=1
elif [ -s "$PASS_FILE" ]; then
  LIBREDESK_SYSTEM_USER_PASSWORD=$(cat "$PASS_FILE")
else
  # Libredesk wants upper and lower case, a number and a symbol.
  printf 'Ld-%s!X9\n' "$(openssl rand -hex 10)" > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  LIBREDESK_SYSTEM_USER_PASSWORD=$(cat "$PASS_FILE")
  log "first start: made the System password in /data/.admin_password."
fi
export LIBREDESK_SYSTEM_USER_PASSWORD

# ---- PUBLIC_URL ----
PUBLIC_URL=${PUBLIC_URL:-}
PUBLIC_URL=${PUBLIC_URL%/}
ICESTORE_ROOT_URL=
case $PUBLIC_URL in
  ""|*"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is not set yet: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7174. Libredesk works without it, but links in emails and the chat widget need it."
    ;;
  *) ICESTORE_ROOT_URL=$PUBLIC_URL ;;
esac
case $PUBLIC_URL in
  https://*) ;;
  *) export LIBREDESK_APP__SERVER__DISABLE_SECURE_COOKIES=true ;;
esac
export ICESTORE_ROOT_URL

# ---- settings for the database, cache and files inside this container ----
export LIBREDESK_APP__ENCRYPTION_KEY="$ENCRYPTION_KEY"
export LIBREDESK_APP__ENV=prod
export LIBREDESK_APP__SERVER__ADDRESS=0.0.0.0:9000
export LIBREDESK_DB__HOST=127.0.0.1 LIBREDESK_DB__PORT=5432 LIBREDESK_DB__USER=libredesk
export LIBREDESK_DB__PASSWORD="$DB_PASSWORD" LIBREDESK_DB__DATABASE=libredesk LIBREDESK_DB__SSL_MODE=disable
export LIBREDESK_REDIS__ADDRESS=127.0.0.1:6379
export LIBREDESK_UPLOAD__FS__UPLOAD_PATH="$DATA/uploads"
[ -n "${LIBREDESK_APP__LOG_LEVEL:-}" ] || export LIBREDESK_APP__LOG_LEVEL=info

# ---- every other blank variable: Libredesk's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: ROOT_URL=${ICESTORE_ROOT_URL:-unset} secure_cookies_off=${LIBREDESK_APP__SERVER__DISABLE_SECURE_COOKIES:-no}"
  exit 0
fi

chown -R redis:redis "$DATA/redis"

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE libredesk LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE libredesk OWNER libredesk;"
  # The schema needs pg_trgm, which only a superuser may add.
  pg_psql -d libredesk -c "CREATE EXTENSION IF NOT EXISTS pg_trgm;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "${ICESTORE_ROOT_URL:-http://[ZIMAOS-IP-ADDRESS]:7174}")"
cred_add EMAIL System
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in LIBREDESK_SYSTEM_USER_PASSWORD)"
else
  cred_add PASSWORD "$LIBREDESK_SYSTEM_USER_PASSWORD"
  cred_note "Also saved in /DATA/AppData/libredesk/data/.admin_password"
fi
cred_note "Sign in with the word System as the email. Then add your own agent account under Admin > Agents."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
