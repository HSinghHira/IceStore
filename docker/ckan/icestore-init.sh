#!/bin/bash
# IceStore start script for CKAN. Runs as root, once per start:
#
#   - /data/secrets.env: the database passwords and SYSADMIN_PASSWORD
#     (the first administrator's password), made on the first start.
#   - /data/ckan.ini: CKAN's settings file; upstream's start script writes
#     this install's SECRET_KEY and API token secret into it once.
#   - /data/storage: uploaded files. /data/solr: the search index (the
#     solr container mounts it).
#   - Every other blank variable is dropped, so the app uses its default.
#   - first start: initdb and the ckan database and role.
#
# Then supervisord runs PostgreSQL and CKAN (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
DATABASE_URL="postgresql://ckan:${DB_PASSWORD}@127.0.0.1:5432/ckan"
export DB_PASSWORD DATABASE_URL

ensure_secret DATASTORE_PASSWORD 24
ensure_secret SYSADMIN_PASSWORD 9
DATASTORE_PASSWORD=$(secret DATASTORE_PASSWORD)
[ -n "${CKAN_SYSADMIN_PASSWORD:-}" ] || CKAN_SYSADMIN_PASSWORD="Ice-$(secret SYSADMIN_PASSWORD)"
: "${CKAN_SYSADMIN_NAME:=ckan_admin}"
: "${CKAN_SYSADMIN_EMAIL:=admin@example.com}"
[ -n "${CKAN_SITE_URL:-}" ] || CKAN_SITE_URL=http://localhost:8488
case "$CKAN_SITE_URL" in
  *"["*) log "CKAN_SITE_URL still says [ZIMAOS-IP-ADDRESS]: set it to http://<your ZimaOS IP>:8488 in the app settings, or sign-in sends you to a wrong address" ;;
esac
CKAN_SITE_URL=${CKAN_SITE_URL%/}
CKAN_SQLALCHEMY_URL="postgresql://ckan:${DB_PASSWORD}@127.0.0.1:5432/ckan"
CKAN_DATASTORE_WRITE_URL="postgresql://ckan:${DB_PASSWORD}@127.0.0.1:5432/datastore"
CKAN_DATASTORE_READ_URL="postgresql://datastore_ro:${DATASTORE_PASSWORD}@127.0.0.1:5432/datastore"
: "${CKAN_SOLR_URL:=http://solr:8983/solr/ckan}"
CKAN_REDIS_URL=redis://127.0.0.1:6379/1
CKAN_STORAGE_PATH=/data/storage
UWSGI_OPTS="--socket /tmp/uwsgi.sock --wsgi-file /srv/app/wsgi.py --module wsgi:application --http 0.0.0.0:5000 --master --enable-threads --lazy-apps -p 2 -L -b 32768 --vacuum --harakiri ${UWSGI_HARAKIRI:-60}"
export CKAN_SYSADMIN_PASSWORD CKAN_SYSADMIN_NAME CKAN_SYSADMIN_EMAIL CKAN_SITE_URL CKAN_SQLALCHEMY_URL \
  CKAN_DATASTORE_WRITE_URL CKAN_DATASTORE_READ_URL CKAN_SOLR_URL CKAN_REDIS_URL CKAN_STORAGE_PATH UWSGI_OPTS DATASTORE_PASSWORD
mkdir -p /data/storage /data/solr
[ -f /data/ckan.ini ] || cp /srv/app/ckan.ini.orig /data/ckan.ini
chown ckan:ckan-sys /data/ckan.ini
chown -R ckan:ckan-sys /data/storage
chown 8983:8983 /data/solr

# ---- every other blank variable: the app's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022


# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/15/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE ckan LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE ckan OWNER ckan;"
  pg_psql -c "CREATE ROLE datastore_ro LOGIN PASSWORD '${DATASTORE_PASSWORD}';" \
          -c "CREATE DATABASE datastore OWNER ckan;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "${CKAN_SITE_URL}"
cred_add USER "${CKAN_SYSADMIN_NAME}"
cred_add PASSWORD "${CKAN_SYSADMIN_PASSWORD}"
cred_note "Also saved in /DATA/AppData/ckan/data/secrets.env (SYSADMIN_PASSWORD, with Ice- in front)."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
