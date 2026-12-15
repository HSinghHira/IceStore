#!/bin/bash
# IceStore start script for Hoppscotch. Runs as root, once per start:
#
#   - /data/secrets.env: DATA_ENCRYPTION_KEY (32 characters; it encrypts the
#     settings saved in the database, so never change it) and the database
#     password, made on first start. A DATA_ENCRYPTION_KEY set in the app
#     settings wins. The JWT and session secrets are made by Hoppscotch
#     itself and kept in its database.
#   - PUBLIC_URL (the address people open) fills every address upstream's
#     .env asks for: VITE_BASE_URL, VITE_ADMIN_URL (/admin), the backend's
#     GraphQL, WebSocket and REST URLs (/backend), WHITELISTED_ORIGINS.
#     Still holding [ZIMAOS-IP-ADDRESS]: http://localhost:7277 is used so the
#     app starts, and the banner says to set it.
#   - Every other blank variable is dropped, so the default is used.
#   - first start: initdb; the hoppscotch role and database are made until
#     both exist (a marker file then skips the check).
#
# Then supervisord runs PostgreSQL and Hoppscotch (svc.sh).
set -euo pipefail

DATA=${ICESTORE_DATA:-/data}
SECRETS=$DATA/secrets.env
PORT=7277
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"
ensure_secret DATA_ENCRYPTION_KEY 16
ensure_secret DB_PASSWORD 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
umask 022
if [ -n "${DATA_ENCRYPTION_KEY:-}" ]; then
  if [ "${#DATA_ENCRYPTION_KEY}" -ne 32 ]; then
    log "DATA_ENCRYPTION_KEY must be exactly 32 characters; using the saved one instead."
    DATA_ENCRYPTION_KEY=$(secret DATA_ENCRYPTION_KEY)
  elif [ "$DATA_ENCRYPTION_KEY" != "$(secret DATA_ENCRYPTION_KEY)" ]; then
    # Save the key from the app settings, so the app keeps it if the
    # setting is removed later.
    cp "$SECRETS" "$SECRETS.previous"
    { grep -v '^DATA_ENCRYPTION_KEY=' "$SECRETS.previous" || true
      echo "DATA_ENCRYPTION_KEY=$DATA_ENCRYPTION_KEY"; } > "$SECRETS.tmp"
    chmod 600 "$SECRETS.tmp"; mv "$SECRETS.tmp" "$SECRETS"
    log "saved the DATA_ENCRYPTION_KEY from the app settings (old secrets.env kept as secrets.env.previous)."
  fi
else
  DATA_ENCRYPTION_KEY=$(secret DATA_ENCRYPTION_KEY)
fi
DB_PASSWORD=$(secret DB_PASSWORD)
DATABASE_URL="postgresql://hoppscotch:${DB_PASSWORD}@127.0.0.1:5432/hoppscotch"
export DATA_ENCRYPTION_KEY DB_PASSWORD DATABASE_URL

# ---- addresses ----
url_note=""
case ${PUBLIC_URL:-} in
  *ZIMAOS-IP-ADDRESS*|"")
    [ -z "${PUBLIC_URL:-}" ] || {
      log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS]: set it to http://<your ZimaOS IP>:$PORT in the app settings."
      url_note="PUBLIC_URL is not set yet. Set it to http://<your ZimaOS IP>:$PORT in the app settings and restart, or Hoppscotch can't reach its backend from other devices."
    }
    PUBLIC_URL="http://localhost:$PORT" ;;
esac
PUBLIC_URL=${PUBLIC_URL%/}
# The WebSocket address follows PUBLIC_URL: wss:// behind https, ws:// on
# plain http (the browser refuses wss:// to a server without TLS).
case $PUBLIC_URL in
  https://*) WS_URL="wss://${PUBLIC_URL#https://}" ;;
  *)         WS_URL="ws://${PUBLIC_URL#http://}" ;;
esac
export VITE_BASE_URL=$PUBLIC_URL
export VITE_SHORTCODE_BASE_URL=${VITE_SHORTCODE_BASE_URL:-$PUBLIC_URL}
export VITE_ADMIN_URL=$PUBLIC_URL/admin
export VITE_BACKEND_GQL_URL=$PUBLIC_URL/backend/graphql
export VITE_BACKEND_WS_URL=$WS_URL/backend/graphql
export VITE_BACKEND_API_URL=$PUBLIC_URL/backend/v1
export WHITELISTED_ORIGINS="${PUBLIC_URL},http://localhost:${PORT},app://localhost_3200,app://hoppscotch${WHITELISTED_ORIGINS:+,$WHITELISTED_ORIGINS}"
export ENABLE_SUBPATH_BASED_ACCESS=true
export PUBLIC_URL

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql18 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
fi
# The role and database are checked on every start, so a first start that
# stopped half way is finished on the next one.
if [ ! -f "$DATA/.db-ready" ]; then
  pg_start_local
  pg_psql -c "DO \$\$ BEGIN IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'hoppscotch') THEN CREATE ROLE hoppscotch LOGIN PASSWORD '${DB_PASSWORD}'; END IF; END \$\$;"
  if [ -z "$(pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname = 'hoppscotch'")" ]; then
    pg_psql -c "CREATE DATABASE hoppscotch OWNER hoppscotch;"
  fi
  pg_stop_local
  touch "$DATA/.db-ready"
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add ADMIN "$(cred_url "$PUBLIC_URL/admin")"
cred_note "No default login. Open the admin dashboard first and finish its setup: pick how people sign in (email needs your SMTP server; GitHub, Google or Microsoft need an OAuth app). The first person to sign in becomes the admin."
[ -z "$url_note" ] || cred_note "$url_note"

exec "$@"
