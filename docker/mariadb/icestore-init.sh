#!/bin/bash
# IceStore start script for MariaDB (the image's entrypoint; runs as root,
# then hands over to linuxserver's /init):
#
#   - MYSQL_ROOT_PASSWORD: set in the app settings wins; blank means the one
#     in /config/.icestore-secrets.env, made on first start. MariaDB only
#     reads it when it makes a new database folder; to change it later,
#     use ALTER USER in SQL.
#   - MYSQL_USER with a blank MYSQL_PASSWORD gets a made password too.
#   - prints the logins in a CREDENTIALS box.
set -euo pipefail

SECRETS=/config/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /config
umask 077
touch "$SECRETS"
ensure_secret MYSQL_ROOT_PASSWORD 12
[ -n "${MYSQL_ROOT_PASSWORD:-}" ] || MYSQL_ROOT_PASSWORD=$(secret MYSQL_ROOT_PASSWORD)
if [ -n "${MYSQL_USER:-}" ]; then
  ensure_secret MYSQL_PASSWORD 12
  [ -n "${MYSQL_PASSWORD:-}" ] || MYSQL_PASSWORD=$(secret MYSQL_PASSWORD)
fi
umask 022

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done
export MYSQL_ROOT_PASSWORD
[ -z "${MYSQL_USER:-}" ] || export MYSQL_PASSWORD

cred_reset
cred_add HOST "<your ZimaOS IP>, port 8528"
cred_add USERNAME root
cred_add PASSWORD "$MYSQL_ROOT_PASSWORD"
if [ -n "${MYSQL_USER:-}" ]; then
  cred_add "APP USER" "$MYSQL_USER"
  cred_add "APP PASSWORD" "$MYSQL_PASSWORD"
  [ -z "${MYSQL_DATABASE:-}" ] || cred_add DATABASE "$MYSQL_DATABASE"
fi
cred_note "These passwords are set when the database is first made."
cred_note "Also saved in /DATA/AppData/mariadb/config/.icestore-secrets.env"
CRED_DELAY=30 /usr/local/lib/icestore/credentials.sh &

exec /init "$@"
