#!/bin/bash
# IceStore start script for ungoogled-chromium (the image's entrypoint; runs as root,
# then hands over to linuxserver's /init):
#
#   - PASSWORD: set in the app settings wins; blank means the one in
#     /config/.icestore-secrets.env, made on first start.
#   - CUSTOM_USER: blank means zima.
#   - prints the login in a CREDENTIALS box once the app answers.
set -euo pipefail

SECRETS=/config/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /config
umask 077
touch "$SECRETS"

ensure_secret PASSWORD 12
[ -n "${PASSWORD:-}" ] || PASSWORD=$(secret PASSWORD)
export PASSWORD
chown "${PUID:-911}:${PGID:-911}" "$SECRETS" 2>/dev/null || true
umask 022
export CUSTOM_USER="${CUSTOM_USER:-zima}"

cred_reset
cred_add URL "https://<your ZimaOS IP>:7874"
cred_add USERNAME "$CUSTOM_USER"
cred_add PASSWORD "$PASSWORD"
cred_note "Open the https address and accept the browser's warning about the self-signed certificate."
cred_note "Also saved in /DATA/AppData/ungoogled-chromium/config/.icestore-secrets.env"
cred_note "To pick your own, set CUSTOM_USER and PASSWORD in the app settings."
/usr/local/lib/icestore/credentials.sh  &

exec /init "$@"
