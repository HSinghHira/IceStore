#!/bin/bash
# IceStore start script for Mail Archiver. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on first start.
#   - ADMIN_PASSWORD: blank means the one in /data/.admin_password, made on
#     first start. Mail Archiver makes the first admin from these settings
#     (Authentication__Username / __Password) and asks for a new password
#     at the first sign-in.
#   - first start: initdb and the MailArchiver database and role.
#
# Then supervisord runs PostgreSQL and Mail Archiver (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PASS_FILE=$DATA/.admin_password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/logs" "$DATA/keys" "$DATA/raw-messages"
umask 077
touch "$SECRETS"
ensure_secret DB_PASS 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASS=$(secret DB_PASS)
export DB_PASS
export ConnectionStrings__DefaultConnection="Host=127.0.0.1;Port=5432;Database=MailArchiver;Username=mailuser;Password=${DB_PASS}"

# ---- admin login ----
ADMIN_USER=${ADMIN_USER:-admin}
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
export Authentication__Username="$ADMIN_USER" Authentication__Password="$ADMIN_PASSWORD"
umask 022

# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE mailuser LOGIN PASSWORD '${DB_PASS}';" \
          -c "CREATE DATABASE \"MailArchiver\" OWNER mailuser;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7417"
cred_add USER "$ADMIN_USER"
cred_add PASSWORD "$ADMIN_PASSWORD"
[ -n "$PASSWORD_SET" ] || cred_note "Also saved in /DATA/AppData/mail-archiver/data/.admin_password"
cred_note "Only used for the first admin. Mail Archiver asks you to change it at the first sign-in."

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
