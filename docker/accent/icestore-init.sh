#!/bin/bash
# IceStore start script for Accent. Runs as root on every start:
#
#   - /data/secrets.env: SECRET_KEY_BASE, SIGNING_SALT, the vault key for
#     machine translation settings and the database password, made once.
#   - PostgreSQL in /data/postgres, made on the first start.
#   - DUMMY_LOGIN_ENABLED: on unless set to 0 or false (then only the
#     GitHub, Google, OIDC ... sign-ins you set up are offered).
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
ensure_secret SECRET_KEY_BASE 64
ensure_secret SIGNING_SALT 16
ensure_b64 VAULT_KEY 32
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD
export SECRET_KEY_BASE=${SECRET_KEY_BASE:-$(secret SECRET_KEY_BASE)}
export SIGNING_SALT=${SIGNING_SALT:-$(secret SIGNING_SALT)}
export MACHINE_TRANSLATIONS_VAULT_KEY=${MACHINE_TRANSLATIONS_VAULT_KEY:-$(secret VAULT_KEY)}

# ---- app settings ----
export DATABASE_URL="postgres://accent:${DB_PASSWORD}@127.0.0.1:5432/accent"
export PORT=4000
CANONICAL_URL=${CANONICAL_URL:-${PUBLIC_URL:-}}
export CANONICAL_URL=${CANONICAL_URL%/}
# Accent redirects every request to CANONICAL_URL's host; keep that off unless
# asked, so the app answers on any address people type.
export DISABLE_CANONICAL_HOST_REDIRECT=${DISABLE_CANONICAL_HOST_REDIRECT:-true}
case "${DUMMY_LOGIN_ENABLED:-1}" in
  0|false|False|FALSE|no) unset DUMMY_LOGIN_ENABLED ;;
  *) export DUMMY_LOGIN_ENABLED=1 ;;
esac
export TZDATA_AUTOUPDATE_DISABLED=${TZDATA_AUTOUPDATE_DISABLED:-true}

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- PostgreSQL ----
mkdir -p "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE accent LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE accent OWNER accent;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7478")"
if [ -n "${DUMMY_LOGIN_ENABLED:-}" ]; then
  cred_note "Sign in with just your email address (no password). Anyone who can open the app can do the same; set up GitHub, Google or OIDC sign-in and DUMMY_LOGIN_ENABLED=false to stop that."
fi

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
