#!/bin/bash
# IceStore start script for LIMBAS. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and the first admin
#     password, made on first start.
#   - first start: initdb and the openlimbas database and role, and a copy
#     of LIMBAS's "dependent" folder (config, uploads, extensions, backups)
#     and local assets into /data.
#
# Then supervisord runs PostgreSQL and Apache (svc.sh). Upstream's own
# entrypoint installs LIMBAS on the first start (LIMBAS_AUTO_INSTALL) with
# the admin name and password set here.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"
ensure_secret DB_PASS 24
ensure_secret ADMIN_PASS 12
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
LIMBAS_DB_PASSWORD=$(secret DB_PASS)
export LIMBAS_DB_PASSWORD
umask 022

# ---- your settings: blank means the default ----
export LIMBAS_USERNAME=${LIMBAS_USERNAME:-admin}
PASSWORD_SET=${LIMBAS_PASSWORD:-}
export LIMBAS_PASSWORD=${LIMBAS_PASSWORD:-$(secret ADMIN_PASS)}
export LIMBAS_PACKAGE=${LIMBAS_PACKAGE:-clean.tar.gz}
export LIMBAS_LANGUAGE=${LIMBAS_LANGUAGE:-2}
export LIMBAS_AUTO_INSTALL=1
[ -n "${LIMBAS_HOST:-}" ] || unset LIMBAS_HOST

# ---- LIMBAS's own folders, kept in /data ----
if [ ! -d "$DATA/dependent" ]; then
  log "first start: copying LIMBAS's dependent folder into /data"
  cp -a /opt/limbas-dependent.dist "$DATA/dependent"
fi
[ -d "$DATA/localassets" ] || cp -a /opt/limbas-localassets.dist "$DATA/localassets"
# Upstream's packages may be newer in a new image: copy any that are missing.
for f in /opt/limbas-dependent.dist/BACKUP/*.tar.gz; do
  [ -e "$DATA/dependent/BACKUP/${f##*/}" ] || cp -a "$f" "$DATA/dependent/BACKUP/"
done
chown -R www-data:www-data "$DATA/dependent" "$DATA/localassets"

# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums --locale=C
  pg_start_local
  pg_psql -c "CREATE ROLE limbas LOGIN PASSWORD '${LIMBAS_DB_PASSWORD}';" \
          -c "CREATE DATABASE openlimbas OWNER limbas;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7421"
cred_add USER "$LIMBAS_USERNAME"
cred_add PASSWORD "$LIMBAS_PASSWORD"
[ -n "$PASSWORD_SET" ] || cred_note "Also saved in /DATA/AppData/limbas/data/secrets.env (ADMIN_PASS)"
cred_note "Only used for the first install. Change it in LIMBAS after you sign in."

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
