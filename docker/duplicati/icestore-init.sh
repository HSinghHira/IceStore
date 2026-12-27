#!/bin/bash
# IceStore start script for Duplicati (the image's entrypoint; runs as root,
# then hands over to linuxserver's /init):
#
#   - DUPLICATI__WEBSERVICE_PASSWORD: set in the app settings wins; blank means the one in
#     /config/.icestore-secrets.env, made on first start.
#   - SETTINGS_ENCRYPTION_KEY: set in the app settings wins; blank means the one in
#     /config/.icestore-secrets.env, made on first start.
#   - prints the login in a CREDENTIALS box once the app answers.
set -euo pipefail

SECRETS=/config/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /config
umask 077
touch "$SECRETS"

ensure_secret DUPLICATI__WEBSERVICE_PASSWORD 12
[ -n "${DUPLICATI__WEBSERVICE_PASSWORD:-}" ] || DUPLICATI__WEBSERVICE_PASSWORD=$(secret DUPLICATI__WEBSERVICE_PASSWORD)
export DUPLICATI__WEBSERVICE_PASSWORD
ensure_secret SETTINGS_ENCRYPTION_KEY 32
[ -n "${SETTINGS_ENCRYPTION_KEY:-}" ] || SETTINGS_ENCRYPTION_KEY=$(secret SETTINGS_ENCRYPTION_KEY)
export SETTINGS_ENCRYPTION_KEY
chown "${PUID:-911}:${PGID:-911}" "$SECRETS" 2>/dev/null || true
umask 022

cred_reset
cred_add URL "http://<your ZimaOS IP>:7646"
cred_add PASSWORD "$DUPLICATI__WEBSERVICE_PASSWORD"
cred_note "Also saved in /DATA/AppData/duplicati/config/.icestore-secrets.env, with the settings encryption key. Keep that file: without the key Duplicati can't read its saved settings."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8200/ &

exec /init "$@"
