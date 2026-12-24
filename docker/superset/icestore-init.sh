#!/bin/bash
# IceStore start script for Apache Superset. Runs as root on every start:
#
#   - /app/superset_home/secrets.env: SUPERSET_SECRET_KEY and the admin
#     password, made on the first start. A value set in the app settings wins.
#   - superset db upgrade and superset init, as the superset user.
#   - First start: the admin account (marker .icestore-admin).
#
# Then it runs upstream's command as the superset user.
set -euo pipefail

DATA=${SUPERSET_HOME:-/app/superset_home}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"
ensure_secret SUPERSET_SECRET_KEY 32
ensure_secret ADMIN_PASSWORD 12
umask 022

export SUPERSET_SECRET_KEY="${SUPERSET_SECRET_KEY:-$(secret SUPERSET_SECRET_KEY)}"
ADMIN_USERNAME=${SUPERSET_ADMIN_USERNAME:-admin}
ADMIN_EMAIL=${SUPERSET_ADMIN_EMAIL:-admin@example.com}
ADMIN_PASSWORD=${SUPERSET_ADMIN_PASSWORD:-$(secret ADMIN_PASSWORD)}

chown -R superset:superset "$DATA"
as_superset() { setpriv --reuid=superset --regid=superset --init-groups "$@"; }

log "upgrading the database"
as_superset superset db upgrade
if [ ! -f "$DATA/.icestore-admin" ]; then
  log "first start: creating the admin account"
  as_superset superset fab create-admin --username "$ADMIN_USERNAME" --firstname Admin \
    --lastname User --email "$ADMIN_EMAIL" --password "$ADMIN_PASSWORD"
  touch "$DATA/.icestore-admin"
fi
log "setting up roles and permissions"
as_superset superset init

cred_reset
cred_add "Username" "$ADMIN_USERNAME"
cred_add "Password" "$ADMIN_PASSWORD"
cred_note "The password is set on the first start. Change it in Superset under Settings, Info."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8088/health &

exec setpriv --reuid=superset --regid=superset --init-groups "$@"
