#!/bin/bash
# IceStore start script for FlexGet (the image's entrypoint; runs as root,
# then hands over to linuxserver's /init):
#
#   - FG_WEBUI_PASSWORD: set in the app settings wins; blank means the one in
#     /config/.icestore-secrets.env, made on first start.
#   - prints the login in a CREDENTIALS box once the app answers.
set -euo pipefail

SECRETS=/config/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /config
umask 077
touch "$SECRETS"

ensure_secret FG_WEBUI_PASSWORD 12
[ -n "${FG_WEBUI_PASSWORD:-}" ] || FG_WEBUI_PASSWORD=$(secret FG_WEBUI_PASSWORD)
export FG_WEBUI_PASSWORD
chown "${PUID:-911}:${PGID:-911}" "$SECRETS" 2>/dev/null || true
umask 022

cred_reset
cred_add URL "http://<your ZimaOS IP>:7648"
cred_add USERNAME "flexget"
cred_add PASSWORD "$FG_WEBUI_PASSWORD"
cred_note "Also saved in /DATA/AppData/flexget/config/.icestore-secrets.env"
cred_note "To pick your own, set FG_WEBUI_PASSWORD in the app settings (FlexGet wants a strong one)."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:5050/ &

exec /init "$@"
