#!/bin/bash
# IceStore start script for Nimbus. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and the first admin's
#     password, made on first start. INITIAL_ADMIN_EMAIL (blank means
#     admin@nimbus.local) and INITIAL_ADMIN_PASSWORD set in the app settings
#     win; Nimbus makes that admin only while it has no users.
#   - DB_HOST / DB_PORT / DB_USER / DB_NAME point at the PostgreSQL inside
#     this container.
#   - Every other blank variable is dropped, so Nimbus uses its default
#     (ZimaOS passes settings left empty as empty strings).
#   - first start: initdb and the nimbus database and role.
#
# Then supervisord runs PostgreSQL and upstream's own start script (svc.sh),
# which makes Nimbus's JWT secret and encryption key and runs its services.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASSWORD 12
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
umask 022

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
DB_HOST=127.0.0.1
DB_PORT=5432
DB_USER=nimbus
DB_NAME=nimbus
export DB_PASSWORD DB_HOST DB_PORT DB_USER DB_NAME
# The first admin, made by Nimbus when it has no users yet.
[ -n "${INITIAL_ADMIN_EMAIL:-}" ] || INITIAL_ADMIN_EMAIL=admin@nimbus.local
[ -n "${INITIAL_ADMIN_PASSWORD:-}" ] || INITIAL_ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
export INITIAL_ADMIN_EMAIL INITIAL_ADMIN_PASSWORD

pg_setup /usr/libexec/postgresql18 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE nimbus LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE nimbus OWNER nimbus;"
  pg_stop_local
fi

cred_reset
cred_add URL "http://<your ZimaOS IP>:7592"
cred_add EMAIL "$INITIAL_ADMIN_EMAIL"
cred_add PASSWORD "$INITIAL_ADMIN_PASSWORD"
cred_note "Change the email and password in your profile. After that, this box is out of date."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
