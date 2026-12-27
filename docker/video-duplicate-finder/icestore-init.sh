#!/bin/sh
# IceStore start script for Video Duplicate Finder (the image's entrypoint; runs as root,
# then hands over to jlesage's /init):
#
#   - https (self-signed) and the login page are turned on by ENV in the
#     Dockerfile; set SECURE_CONNECTION or WEB_AUTHENTICATION to 0 to undo
#   - WEB_AUTHENTICATION_PASSWORD set in the app settings wins; blank means
#     the one in /config/.icestore-secrets.env, made on first start
#   - WEB_AUTHENTICATION_USERNAME blank means zima
#   - prints the login in a CREDENTIALS box once the GUI answers
set -eu

SECRETS=/config/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /config
umask 077
touch "$SECRETS"
if ! grep -q '^PASSWORD=' "$SECRETS"; then
  # No openssl in this image: read /dev/urandom directly.
  echo "PASSWORD=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')" >> "$SECRETS"
  log "made a login password"
fi
umask 022
[ -n "${WEB_AUTHENTICATION_PASSWORD:-}" ] || WEB_AUTHENTICATION_PASSWORD=$(secret PASSWORD)
export WEB_AUTHENTICATION_PASSWORD
export WEB_AUTHENTICATION_USERNAME="${WEB_AUTHENTICATION_USERNAME:-zima}"

cred_reset
cred_add URL "https://<your ZimaOS IP>:8137"
cred_add USERNAME "$WEB_AUTHENTICATION_USERNAME"
cred_add PASSWORD "$WEB_AUTHENTICATION_PASSWORD"
cred_note "Open the https address and accept the browser's warning about the self-signed certificate."
cred_note "Also saved in /DATA/AppData/video-duplicate-finder/config/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh &

exec /init "$@"
