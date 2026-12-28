#!/bin/bash
# IceStore start script for the UniFi Network Application (the image's
# entrypoint; runs as root, then hands over to linuxserver's /init). UniFi
# needs MongoDB; this image runs MongoDB 4.4 inside the container (s6
# service svc-mongo on 127.0.0.1:27017, data in /config/mongo), so it is one
# app with one folder.
#
#   - The database password (inside the container only) is made on first
#     start and kept in /config/.icestore-secrets.env.
#   - UniFi's own setup wizard makes your admin account on first visit.
set -euo pipefail

SECRETS=/config/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /config
umask 077
touch "$SECRETS"
ensure_secret MONGO_PASS 20
umask 022

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

export MONGO_HOST=127.0.0.1 MONGO_PORT=27017 MONGO_USER=unifi MONGO_DBNAME=unifi MONGO_AUTHSOURCE=admin MONGO_TLS=false
MONGO_PASS=$(secret MONGO_PASS)
export MONGO_PASS

log "Open https://<your ZimaOS IP>:8538 and follow UniFi's setup to make your admin account."
log "Point devices at http://<your ZimaOS IP>:8539/inform (set-inform) to adopt them."

exec /init "$@"
