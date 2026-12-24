#!/bin/bash
# IceStore start script for AdventureLog. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on first start.
#   - DJANGO_ADMIN_PASSWORD: blank means the one in /data/.admin_password,
#     made on first start. AdventureLog uses it when it makes the admin on
#     the first start only.
#   - SITE_URL: AdventureLog only accepts sign-ins from this address. While it
#     still has [ZIMAOS-IP-ADDRESS], localhost is used and the log says so.
#   - Every other blank variable is dropped, so AdventureLog uses its default.
#   - first start: initdb, the database, its role and the PostGIS extension.
#
# Then PostgreSQL starts for upstream's entrypoint (migrations, admin, world
# data), which hands over to supervisord through adventurelog-handoff.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PASS_FILE=$DATA/.admin_password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" /code/media
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket

# ---- database settings for upstream's entrypoint ----
export PGHOST=127.0.0.1 POSTGRES_DB=database POSTGRES_USER=adventure POSTGRES_PASSWORD="$DB_PASSWORD"

# ---- first admin ----
[ -n "${DJANGO_ADMIN_USERNAME:-}" ] || DJANGO_ADMIN_USERNAME=admin
[ -n "${DJANGO_ADMIN_EMAIL:-}" ] || DJANGO_ADMIN_EMAIL=admin@example.com
PASSWORD_SET=
if [ -n "${DJANGO_ADMIN_PASSWORD:-}" ]; then
  PASSWORD_SET=1
elif [ -s "$PASS_FILE" ]; then
  DJANGO_ADMIN_PASSWORD=$(cat "$PASS_FILE")
else
  openssl rand -hex 12 > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  DJANGO_ADMIN_PASSWORD=$(cat "$PASS_FILE")
  log "first start: made the admin password in /data/.admin_password."
fi
export DJANGO_ADMIN_USERNAME DJANGO_ADMIN_EMAIL DJANGO_ADMIN_PASSWORD

# ---- SITE_URL ----
SITE_URL=${SITE_URL:-http://[ZIMAOS-IP-ADDRESS]:7572}
case $SITE_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "SITE_URL is still $SITE_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7572. Until then AdventureLog only lets you sign in at http://localhost:7572."
    SITE_URL=${SITE_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export SITE_URL

# ---- every other blank variable: AdventureLog's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/16/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE adventure LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE database OWNER adventure;"
  pg_psql -d database -c "CREATE EXTENSION IF NOT EXISTS postgis;"
  pg_stop_local
fi
# Started here for upstream's entrypoint; adventurelog-handoff stops it and
# supervisord runs it from then on.
as_pg "$PGBIN/pg_ctl" -D "$PG_DIR" \
  -o "-c listen_addresses=127.0.0.1 -c port=5432 -c unix_socket_directories=/run/postgresql" -w start >/dev/null
# Keep the role's password the same as /data/secrets.env.
pg_psql -c "ALTER ROLE adventure PASSWORD '${DB_PASSWORD}';" >/dev/null

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "$SITE_URL")"
cred_add USERNAME "$DJANGO_ADMIN_USERNAME"
cred_add PASSWORD "$DJANGO_ADMIN_PASSWORD"
if [ -z "$PASSWORD_SET" ]; then
  cred_note "Also saved in /DATA/AppData/adventurelog/data/.admin_password"
fi
cred_note "The admin is made on the first start only; change the password in the app later."
# The first start downloads world data before the web page answers.
CRED_WAIT_SECONDS=1800 /usr/local/lib/icestore/credentials.sh http://127.0.0.1:80/health &

# Upstream's entrypoint: wait for the database, migrate, make the admin,
# download countries, then the handoff to supervisord.
exec /aio/entrypoint.sh /usr/local/bin/adventurelog-handoff
