#!/bin/bash
# IceStore start script for Your Spotify (the image's entrypoint; runs as
# root, then hands over to linuxserver's /init). Your Spotify needs MongoDB;
# this image runs MongoDB 8.0 inside the container (s6 service svc-mongo on
# 127.0.0.1:27017, data in /config/mongo), so it is one app with one folder.
#
#   - APP_URL: the address people open the app at. Spotify sends you back
#     to APP_URL/api/oauth/spotify/callback after you sign in, and only
#     allows https addresses there (or 127.0.0.1 on the same machine).
#   - CORS: blank means APP_URL.
set -euo pipefail
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

case "${APP_URL:-}" in
  ''|*'[ZIMAOS-IP-ADDRESS]'*)
    while :; do
      log "Set APP_URL in the app settings to the address you open Your Spotify at (an https address, see the tips), then restart the app."
      sleep 60
    done
    ;;
esac
APP_URL=${APP_URL%/}
export APP_URL
export CORS="${CORS:-$APP_URL}"
export MONGO_ENDPOINT=mongodb://127.0.0.1:27017/your_spotify
if [ -z "${SPOTIFY_PUBLIC:-}" ] || [ -z "${SPOTIFY_SECRET:-}" ]; then
  log "SPOTIFY_PUBLIC and SPOTIFY_SECRET are not set: sign-in with Spotify will not work until you add them."
fi
log "In your Spotify app, the Redirect URI must be ${APP_URL}/api/oauth/spotify/callback"

exec /init "$@"
