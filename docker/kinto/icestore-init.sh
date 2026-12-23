#!/bin/bash
# IceStore start script for Kinto. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and the admin password, made
#     on the first start (an ADMIN_PASSWORD you set yourself wins).
#   - first start: /data/kinto.ini from `kinto init` (PostgreSQL backends,
#     its own random HMAC secrets, listening on every address). It is yours
#     to edit afterwards and is never overwritten.
#   - first start: the database and its user.
#
# Then supervisord runs PostgreSQL and Kinto (svc.sh), which migrates the
# database and creates or updates the admin account.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASSWORD_GEN 10
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
umask 022
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD_GEN)
export ADMIN_USER=${ADMIN_USER:-admin} ADMIN_PASSWORD DB_PASSWORD KINTO_INI=$DATA/kinto.ini

if [ ! -s "$KINTO_INI" ]; then
  log "first start: writing $KINTO_INI"
  (cd /tmp && kinto init --ini "$KINTO_INI" --backend=postgresql --cache-backend=postgresql \
     --host 0.0.0.0 -q) 2>/dev/null
  url="postgresql://kinto:${DB_PASSWORD}@127.0.0.1:5432/kinto"
  sed -i "s#postgresql://postgres:postgres@localhost/postgres#${url}#" "$KINTO_INI"
  grep -q "$url" "$KINTO_INI" || { log "kinto init did not write the database address"; exit 1; }
  # Upstream's template logs every database call (DEBUG); INFO is plenty.
  sed -i '/^\[logger_kinto\]/,/^qualname/ s/^level = DEBUG/level = INFO/' "$KINTO_INI"
fi
# Keep the database password in kinto.ini current.
sed -i -E "s#(postgresql://kinto:)[^@]*@#\1${DB_PASSWORD}@#" "$KINTO_INI"
chown app:app "$KINTO_INI"
chmod 600 "$KINTO_INI"

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/lib/postgresql/15/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE kinto LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE kinto OWNER kinto ENCODING 'UTF8';"
  pg_stop_local
fi

cred_reset
cred_add "ADMIN PAGE" "http://<your ZimaOS IP>:7936/v1/admin/"
cred_add "API" "http://<your ZimaOS IP>:7936/v1/"
cred_add USER "$ADMIN_USER"
cred_add PASSWORD "$ADMIN_PASSWORD"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8888/v1/__heartbeat__ &

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
