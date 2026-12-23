#!/bin/sh
# IceStore start script for Flame. Upstream's image sets PASSWORD=flame_password,
# the same for every install. This script makes a password per install, keeps
# it in /app/data/icestore, shows it in the CREDENTIALS banner, and then hands
# over to upstream's start command. Flame makes its own SECRET in the data
# folder, so that is left alone.
#
#   - PASSWORD set to anything but flame_password (app settings): used as is.
#   - PASSWORD blank or flame_password: /app/data/icestore/password, made on
#     first start.
set -eu

STATE=/app/data/icestore
log() { echo "[icestore] $*"; }

mkdir -p "$STATE"
umask 077

rand() { tr -dc 'A-Za-z0-9' < /dev/urandom | head -c "$1"; }

case "${PASSWORD:-}" in
  ''|flame_password)
    if [ ! -s "$STATE/password" ]; then
      rand 20 > "$STATE/password.tmp"
      mv "$STATE/password.tmp" "$STATE/password"
      log "first start: made the password in $STATE/password"
    fi
    PASSWORD=$(cat "$STATE/password")
    MADE=1 ;;
  *) MADE=0 ;;
esac
export PASSWORD

# ---- CREDENTIALS banner (docker/_common) ----
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7357"
if [ "$MADE" = 1 ]; then
  cred_add PASSWORD "$PASSWORD"
  cred_note "Also saved in /DATA/AppData/flame/data/icestore/password"
else
  cred_note "Sign in with the PASSWORD from the app settings."
fi
cred_note "Anyone can view the page; the password is only needed to edit it."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:5005/ &

exec "$@"
