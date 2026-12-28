#!/bin/bash
# IceStore start script for Pydio Cells (the image's entrypoint; runs as
# root, then hands over to linuxserver's /init). Pydio Cells needs a MySQL
# database; this image runs MariaDB inside the container (s6 service
# svc-mariadb on 127.0.0.1:3306, data in /config/mysql), so it is one app
# with one folder.
#
#   - The database password is made on first start and kept in
#     /config/.icestore-secrets.env. The setup wizard asks for it once; it is
#     in the CREDENTIALS box.
#   - EXTERNALURL: the address people open Cells at. SERVER_IP: blank means
#     the host part of EXTERNALURL, for the self-signed certificate.
set -euo pipefail

SECRETS=/config/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /config
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 16
umask 022

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

export DB_DATABASE=cells DB_USERNAME=cells
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD
case "${EXTERNALURL:-}" in
  ''|*'[ZIMAOS-IP-ADDRESS]'*)
    # Cells signs people in with redirects to this address, so it must be
    # the real one. Wait here, saying so, instead of starting half-broken.
    while :; do
      log "Set EXTERNALURL in the app settings to https://<your ZimaOS IP>:8537 (your server's real IP), then restart the app."
      sleep 60
    done
    ;;
esac
export EXTERNALURL
if [ -z "${SERVER_IP:-}" ]; then
  _h=${EXTERNALURL#*://}; _h=${_h%%/*}; _h=${_h%:*}
  SERVER_IP=$_h
fi
case $SERVER_IP in
  *[!0-9.]*|'') SERVER_IP=0.0.0.0 ;;
esac
export SERVER_IP

cred_reset
cred_add URL "$(cred_url "$EXTERNALURL")"
if [ ! -f /config/pydio.json ]; then
  cred_note "First start: the setup wizard asks for a database. Use these:"
fi
cred_add "DB HOST" 127.0.0.1
cred_add "DB PORT" 3306
cred_add "DB NAME" cells
cred_add "DB USER" cells
cred_add "DB PASSWORD" "$DB_PASSWORD"
cred_note "Also saved in /DATA/AppData/pydio-cells/config/.icestore-secrets.env"
CRED_DELAY=60 /usr/local/lib/icestore/credentials.sh &

exec /init "$@"
