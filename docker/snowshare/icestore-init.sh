#!/bin/bash
# IceStore start script for SnowShare. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and NEXTAUTH_SECRET, made on
#     the first start (a NEXTAUTH_SECRET you set yourself wins).
#   - NEXTAUTH_URL: while it still holds the [ZIMAOS-IP-ADDRESS] placeholder,
#     http://localhost:7934 is used and the log says what to set.
#   - TELEMETRY is off unless you turn it on.
#   - first start: the database and its user.
#
# Then supervisord runs PostgreSQL and SnowShare (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" /app/uploads
chown snowshare:snowshare /app/uploads
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_b64 NEXTAUTH_SECRET_GEN 32
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
umask 022
[ -n "${NEXTAUTH_SECRET:-}" ] || NEXTAUTH_SECRET=$(secret NEXTAUTH_SECRET_GEN)

export DATABASE_URL="postgres://snowshare:${DB_PASSWORD}@127.0.0.1:5432/snowshare"
export DB_PASSWORD NEXTAUTH_SECRET PORT=3000
export PRISMA_CLIENT_ENGINE_TYPE=library NODE_ENV=production
export TELEMETRY=${TELEMETRY:-false}
export ALLOW_SIGNUP=${ALLOW_SIGNUP:-true}
export TRUSTED_PROXY_COUNT=${TRUSTED_PROXY_COUNT:-0}

case ${NEXTAUTH_URL:-} in
  ''|*'[ZIMAOS-IP-ADDRESS]'*)
    log "NEXTAUTH_URL still holds [ZIMAOS-IP-ADDRESS]; using http://localhost:7934."
    log "Set NEXTAUTH_URL to http://<your ZimaOS IP>:7934 in the app settings so sign-in and share links work from other devices."
    NEXTAUTH_URL=http://localhost:7934 ;;
esac
export NEXTAUTH_URL

# ---- your settings: blank means SnowShare's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE snowshare LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE snowshare OWNER snowshare;"
  pg_stop_local
fi

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
