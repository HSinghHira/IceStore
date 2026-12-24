#!/bin/bash
# IceStore start script for SplitPro. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and NEXTAUTH_SECRET, made on
#     first start (a NEXTAUTH_SECRET you set in the app settings wins).
#   - DATABASE_URL points at the PostgreSQL inside this container.
#   - NEXTAUTH_URL still holding [ZIMAOS-IP-ADDRESS]: localhost is used so
#     the server starts, and the log says what to do.
#   - every other blank variable is dropped, so SplitPro uses its default
#     (ZimaOS passes settings left empty as empty strings).
#   - first start: initdb, the splitpro role and database.
#
# Then supervisord runs PostgreSQL and SplitPro (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$DATA/postgres" /app/uploads
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_b64 NEXTAUTH_SECRET_GEN 32
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
[ -n "${NEXTAUTH_SECRET:-}" ] || NEXTAUTH_SECRET=$(secret NEXTAUTH_SECRET_GEN)
umask 022

URL=${NEXTAUTH_URL:-http://[ZIMAOS-IP-ADDRESS]:7612}
case $URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "NEXTAUTH_URL is still $URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, or sign-in will send you to localhost"
    URL=${URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
NEXTAUTH_URL=${URL%/}
NEXTAUTH_URL_INTERNAL=${NEXTAUTH_URL_INTERNAL:-http://localhost:3000}
DATABASE_URL="postgresql://splitpro:${DB_PASSWORD}@127.0.0.1:5432/splitpro"
RECURRENCE_TIME_ZONE=${RECURRENCE_TIME_ZONE:-${TZ:-UTC}}
UPLOAD_DIR=${UPLOAD_DIR:-/app/uploads}
export DB_PASSWORD NEXTAUTH_SECRET NEXTAUTH_URL NEXTAUTH_URL_INTERNAL DATABASE_URL RECURRENCE_TIME_ZONE UPLOAD_DIR
export PORT=3000 HOSTNAME=0.0.0.0
chown -R node:node /app/uploads 2>/dev/null || true

[ -z "${AIO_DRY_RUN:-}" ] || exit 0

pg_setup /usr/libexec/postgresql18 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  # SplitPro's migrations create the pg_cron extension, which needs a
  # superuser (upstream connects as postgres). The database only listens
  # on 127.0.0.1 inside this container.
  pg_psql -c "CREATE ROLE splitpro LOGIN SUPERUSER PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE splitpro OWNER splitpro;"
  pg_stop_local
fi

cred_reset
cred_add URL "http://<your ZimaOS IP>:7612"
cred_note "Sign in by email (set EMAIL_SERVER_HOST and the other SMTP settings) or with Google, Authentik, Keycloak or OIDC; without one of them nobody can sign in"

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
