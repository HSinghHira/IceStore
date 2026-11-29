#!/bin/sh
# IceStore start script for Icon Shelf. Upstream exits unless
# ICON_SHELF_PASSWORD is set to 12+ characters, so this makes one per install
# and keeps it in the icons folder (files named .icon-shelf-* are ignored by
# the library), then starts the app.
#   - A password set in the app settings (12+ characters) is used and saved.
#   - Blank, missing or too short: the saved one is used, or a new one is made.
set -eu

DIR=${ICON_DIR:-/icons}
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

# ZimaOS passes settings left empty as empty strings; drop them so upstream's
# defaults apply.
for v in ICON_SHELF_USERNAME ICON_SHELF_PASSWORD ICON_SHELF_RESCAN_SECONDS; do
  eval "_v=\${$v:-}"
  [ -n "$_v" ] || unset "$v"
done

mkdir -p "$DIR"
PW_FILE="$DIR/.icon-shelf-icestore-password"
_pw=${ICON_SHELF_PASSWORD:-}
if [ -n "$_pw" ] && [ "${#_pw}" -lt 12 ]; then
  log "ICON_SHELF_PASSWORD is shorter than 12 characters; using the saved password instead"
  _pw=""
fi
( umask 077
  if [ -n "$_pw" ]; then
    printf '%s' "$_pw" > "$PW_FILE.tmp" && mv "$PW_FILE.tmp" "$PW_FILE"
  elif [ ! -s "$PW_FILE" ]; then
    head -c 9 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$PW_FILE.tmp" && mv "$PW_FILE.tmp" "$PW_FILE"
    log "first start: made the sign-in password ($PW_FILE)"
  fi )
ICON_SHELF_PASSWORD=$(cat "$PW_FILE")
export ICON_SHELF_PASSWORD

cred_reset
cred_add "URL" "http://<your ZimaOS IP>:7010"
cred_add "USERNAME" "${ICON_SHELF_USERNAME:-admin}"
cred_add "PASSWORD" "$ICON_SHELF_PASSWORD"
cred_note "To pick your own password, set ICON_SHELF_PASSWORD (12+ characters) in the app settings."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/favicon.svg &

exec "$@"
