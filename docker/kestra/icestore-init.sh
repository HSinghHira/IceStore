#!/bin/bash
# IceStore start script for Kestra. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on first start.
#   - first start: initdb and the kestra database and role.
#   - KESTRA_CONFIGURATION: upstream's compose settings (PostgreSQL
#     repository and queue, local storage in /data/storage), with the
#     anonymous usage report off, unless you set your own.
#
# Then supervisord runs PostgreSQL and Kestra (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/storage" "$DATA/tmp"
umask 077
touch "$SECRETS"
ensure_secret DB_PASS 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASS=$(secret DB_PASS)
export DB_PASS
umask 022

KESTRA_URL=${KESTRA_URL:-http://localhost:7419/}
case $KESTRA_URL in
  *"[ZIMAOS-IP-ADDRESS]"*) KESTRA_URL=http://localhost:7419/ ;;
esac
if [ -z "${KESTRA_CONFIGURATION:-}" ]; then
  KESTRA_CONFIGURATION=$(cat <<YAML
datasources:
  postgres:
    url: jdbc:postgresql://127.0.0.1:5432/kestra
    driverClassName: org.postgresql.Driver
    username: kestra
    password: ${DB_PASS}
kestra:
  repository:
    type: postgres
  storage:
    type: local
    local:
      base-path: "/data/storage"
  queue:
    type: postgres
  tasks:
    tmp-dir:
      path: /data/tmp
  url: ${KESTRA_URL}
  anonymous-usage-report:
    enabled: ${KESTRA_USAGE_REPORT:-false}
YAML
)
fi
export KESTRA_CONFIGURATION
chown -R kestra:kestra "$DATA/storage" "$DATA/tmp"

# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/18/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE kestra LOGIN PASSWORD '${DB_PASS}';" \
          -c "CREATE DATABASE kestra OWNER kestra;"
  pg_stop_local
fi

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
