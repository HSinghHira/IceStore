#!/bin/bash
# IceStore start script for NZBGet (the image's entrypoint; runs as root,
# then hands over to linuxserver's /init):
#
#   - NZBGET_PASS: set in the app settings wins; blank means the one in
#     /config/.icestore-secrets.env, made on first start.
#   - NZBGET_USER: blank means nzbget.
#   - prints the login in a CREDENTIALS box once the app answers.
set -euo pipefail

SECRETS=/config/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /config
umask 077
touch "$SECRETS"

ensure_secret NZBGET_PASS 12
[ -n "${NZBGET_PASS:-}" ] || NZBGET_PASS=$(secret NZBGET_PASS)
export NZBGET_PASS
chown "${PUID:-911}:${PGID:-911}" "$SECRETS" 2>/dev/null || true
umask 022
export NZBGET_USER="${NZBGET_USER:-nzbget}"

cred_reset
cred_add URL "http://<your ZimaOS IP>:7647"
cred_add USERNAME "$NZBGET_USER"
cred_add PASSWORD "$NZBGET_PASS"
cred_note "Also saved in /DATA/AppData/nzbget/config/.icestore-secrets.env"
cred_note "NZBGet uses this login on every start. To pick your own, set NZBGET_USER and NZBGET_PASS in the app settings."
/usr/local/lib/icestore/credentials.sh &

exec /init "$@"
