#!/bin/bash
# IceStore start script for HelpDesk. Runs as root, once per start:
#
#   - /data/secrets.env: SETUP_TOKEN (to create the first administrator),
#     TOTP_ENCRYPTION_KEY (authenticator sign-in) and the database password,
#     made on first start. Values set in the app settings win.
#   - APP_BASE_URL: the address in links HelpDesk sends. While it still has
#     [ZIMAOS-IP-ADDRESS], HelpDesk's default is used and the log says what
#     to do.
#   - SESSION_COOKIE_SECURE is false by default, because ZimaOS serves the
#     app over plain http; set it to true behind an https reverse proxy.
#   - Every other blank variable is dropped, so HelpDesk uses its default.
#   - first start: initdb and the helpdesk database and role.
#
# Then supervisord runs PostgreSQL, the API and nginx (svc.sh).
set -euo pipefail

DATA=${ICESTORE_DATA:-/data}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

mkdir -p "$DATA/postgres" "$DATA/attachments"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret SETUP_TOKEN 32
ensure_secret TOTP_ENCRYPTION_KEY 32
ensure_secret DB_PASSWORD 24
[ -n "${SETUP_TOKEN:-}" ] || SETUP_TOKEN=$(secret SETUP_TOKEN)
[ -n "${TOTP_ENCRYPTION_KEY:-}" ] || TOTP_ENCRYPTION_KEY=$(secret TOTP_ENCRYPTION_KEY)
DB_PASSWORD=$(secret DB_PASSWORD)
[ ${#SETUP_TOKEN} -ge 32 ] && [ ${#TOTP_ENCRYPTION_KEY} -ge 32 ] && [ -n "$DB_PASSWORD" ] || { log "could not make the secrets (is openssl missing?)"; exit 1; }
export SETUP_TOKEN TOTP_ENCRYPTION_KEY DB_PASSWORD

# ---- APP_BASE_URL ----
APP_BASE_URL=${APP_BASE_URL:-}
APP_BASE_URL=${APP_BASE_URL%/}
case $APP_BASE_URL in
  ""|*"[ZIMAOS-IP-ADDRESS]"*)
    log "APP_BASE_URL is not set yet: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7247. HelpDesk works without it, but links in emails need it."
    unset APP_BASE_URL ;;
  *) export APP_BASE_URL ;;
esac

# ---- the database and folders inside this container ----
export NODE_ENV=production PORT=3000
export DATABASE_URL="postgresql://helpdesk:${DB_PASSWORD}@127.0.0.1:5432/helpdesk"
export ATTACHMENT_STORAGE_DIR="$DATA/attachments"
[ -n "${SESSION_COOKIE_SECURE:-}" ] || export SESSION_COOKIE_SECURE=false
[ -n "${TRUST_PROXY_HOPS:-}" ] || export TRUST_PROXY_HOPS=1

# ---- every other blank variable: HelpDesk's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: token_len=${#SETUP_TOKEN} totp_len=${#TOTP_ENCRYPTION_KEY} base=${APP_BASE_URL:-unset} secure=$SESSION_COOKIE_SECURE"
  exit 0
fi

chown -R node:node "$DATA/attachments"

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/lib/postgresql/18/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE helpdesk LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE helpdesk OWNER helpdesk;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "${APP_BASE_URL:-http://[ZIMAOS-IP-ADDRESS]:7247}")"
cred_add "SETUP TOKEN" "$SETUP_TOKEN"
cred_note "Open the address and enter the setup token to create the first administrator."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
