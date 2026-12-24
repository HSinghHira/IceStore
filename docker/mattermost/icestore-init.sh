#!/bin/bash
# IceStore start script for Mattermost. Runs as root on every start:
#
#   - /data/secrets.env: the database password,
#     made on the first start. A value set in the app settings wins.
#   - Mattermost keeps its settings in the database (MM_CONFIG), and files,
#     logs and plugins in /data.
#   - Every blank variable is dropped, so Mattermost uses its default.
#   - First start: initdb, then the mattermost database and role.
#
# Then supervisord runs PostgreSQL and Mattermost (svc.sh).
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
export DB_PASSWORD

export MM_CONFIG="postgres://mattermost:${DB_PASSWORD}@127.0.0.1:5432/mattermost?sslmode=disable&connect_timeout=10"
export MM_SQLSETTINGS_DRIVERNAME=postgres
export MM_SQLSETTINGS_DATASOURCE="$MM_CONFIG"
export MM_FILESETTINGS_DIRECTORY=/data/files/ MM_LOGSETTINGS_FILELOCATION=/data/logs
export MM_PLUGINSETTINGS_DIRECTORY=/data/plugins MM_PLUGINSETTINGS_CLIENTDIRECTORY=/data/client-plugins
export MM_SERVICESETTINGS_SITEURL="${MM_SERVICESETTINGS_SITEURL:-http://localhost:7748}"
export MM_SERVICESETTINGS_LISTENADDRESS=:8065

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p /data/files /data/logs /data/plugins /data/client-plugins
chown 2000:2000 /data/files /data/logs /data/plugins /data/client-plugins

# ---- PostgreSQL ----
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE mattermost LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE mattermost OWNER mattermost;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_note "Open Mattermost and create the first account: it becomes the system admin."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
