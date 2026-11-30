#!/bin/sh
# IceStore start script for SillyTavern. Makes this install's password once,
# keeps it in config/, turns on basic auth and turns off the IP whitelist
# (which only allows the same machine), then hands over to upstream's
# entrypoint.
#   - A password set in the app settings (SILLYTAVERN_BASICAUTHUSER_PASSWORD)
#     is used and saved.
#   - Blank, missing or upstream's "password": the saved one, or a new one.
set -eu

DIR=/home/node/app/config
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DIR"
f="$DIR/.icestore-password"
case "${SILLYTAVERN_BASICAUTHUSER_PASSWORD:-}" in
  ""|password) ;;
  *) (umask 077; printf '%s' "$SILLYTAVERN_BASICAUTHUSER_PASSWORD" > "$f.tmp" && mv "$f.tmp" "$f") ;;
esac
if [ ! -s "$f" ]; then
  (umask 077; head -c 9 /dev/urandom | base64 | tr -d '\n/+=' > "$f.tmp" && mv "$f.tmp" "$f")
  log "first start: made the SillyTavern password ($f)"
fi
SILLYTAVERN_BASICAUTHUSER_PASSWORD=$(cat "$f")
SILLYTAVERN_BASICAUTHUSER_USERNAME=${SILLYTAVERN_BASICAUTHUSER_USERNAME:-user}
SILLYTAVERN_BASICAUTHMODE=${SILLYTAVERN_BASICAUTHMODE:-true}
SILLYTAVERN_WHITELISTMODE=${SILLYTAVERN_WHITELISTMODE:-false}
SILLYTAVERN_HEARTBEATINTERVAL=${SILLYTAVERN_HEARTBEATINTERVAL:-30}
export SILLYTAVERN_BASICAUTHUSER_PASSWORD SILLYTAVERN_BASICAUTHUSER_USERNAME \
  SILLYTAVERN_BASICAUTHMODE SILLYTAVERN_WHITELISTMODE SILLYTAVERN_HEARTBEATINTERVAL

cred_reset
cred_add "URL" "http://<your ZimaOS IP>:7021"
cred_add "USER" "$SILLYTAVERN_BASICAUTHUSER_USERNAME"
cred_add "PASSWORD" "$SILLYTAVERN_BASICAUTHUSER_PASSWORD"
cred_note "Your browser asks for these when you open SillyTavern."
# The whole site asks for the password, so wait a fixed time, not for a page.
CRED_DELAY=25 /usr/local/lib/icestore/credentials.sh &

exec "$@"
