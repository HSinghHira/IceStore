#!/bin/bash
# IceStore start script for OpenSSH Server (the image's entrypoint; runs as
# root, then hands over to linuxserver's /init):
#
#   - USER_NAME: blank means zima.
#   - USER_PASSWORD: set in the app settings wins; blank means the one in
#     /config/.icestore-secrets.env, made on first start.
#   - PASSWORD_ACCESS: blank means true, so you can sign in with the
#     password above; set it to false once you have added PUBLIC_KEY.
#   - prints the login in a CREDENTIALS box.
set -euo pipefail

SECRETS=/config/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /config
umask 077
touch "$SECRETS"
ensure_secret USER_PASSWORD 10
[ -n "${USER_PASSWORD:-}" ] || USER_PASSWORD=$(secret USER_PASSWORD)
umask 022

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done
export USER_PASSWORD
export USER_NAME="${USER_NAME:-zima}"
export PASSWORD_ACCESS="${PASSWORD_ACCESS:-true}"

cred_reset
cred_add SSH "ssh -p 8525 ${USER_NAME}@<your ZimaOS IP>"
cred_add USERNAME "$USER_NAME"
cred_add PASSWORD "$USER_PASSWORD"
if [ "$PASSWORD_ACCESS" = "true" ]; then
  cred_note "Password sign-in is on. Add PUBLIC_KEY and set PASSWORD_ACCESS=false to use keys only."
else
  cred_note "Password sign-in is off: sign in with the key in PUBLIC_KEY."
fi
cred_note "Also saved in /DATA/AppData/openssh-server/config/.icestore-secrets.env"
CRED_DELAY=15 /usr/local/lib/icestore/credentials.sh &

exec /init "$@"
