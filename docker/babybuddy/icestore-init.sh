#!/bin/bash
# IceStore start script for Baby Buddy (the image's entrypoint; runs as root,
# then hands over to linuxserver's /init):
#
#   - ADMIN_PASSWORD: set in the app settings wins; blank means the one in
#     /config/.icestore-secrets.env, made on first start.
#   - Baby Buddy makes its first user as admin / admin. The one-shot
#     /custom-cont-init.d/90-icestore-admin (run by /init after the
#     migrations) changes that password to ADMIN_PASSWORD, only while the
#     account still has the default one, so a password you changed stays.
#   - prints the login in a CREDENTIALS box once the app answers.
set -euo pipefail

SECRETS=/config/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /config
umask 077
touch "$SECRETS"
ensure_secret ADMIN_PASSWORD 10
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
export ICESTORE_ADMIN_PASSWORD="$ADMIN_PASSWORD"
unset ADMIN_PASSWORD
umask 022

# ZimaOS passes settings left empty as empty strings; drop them so the app
# uses its own defaults.
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add URL "http://<your ZimaOS IP>:8518"
cred_add USERNAME admin
cred_add PASSWORD "$ICESTORE_ADMIN_PASSWORD"
cred_note "Change it under your user's settings after you sign in."
cred_note "Also saved in /DATA/AppData/babybuddy/config/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8000/ &

exec /init "$@"
