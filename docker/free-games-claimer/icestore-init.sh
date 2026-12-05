#!/bin/sh
# IceStore start script for free-games-claimer-remaster (Debian, root; the
# upstream entrypoint drops to PUID:PGID and chowns /fgc/data itself).
#
#   - Settings left blank in ZimaOS are dropped, so upstream's defaults apply.
#   - VNC_PASSWORD set: used as is. Blank: the password in
#     /fgc/data/.icestore-vnc-password, made on the first start (8 characters,
#     TurboVNC only reads 8) and shown in the CREDENTIALS banner.
#   - VNC_URL (the link in notifications) still holding [ZIMAOS-IP-ADDRESS]:
#     replaced by http://localhost:7144, with a log line saying how to fix it.
set -eu

PORT=7144
DATA=/fgc/data
PASS_FILE=$DATA/.icestore-vnc-password
log() { echo "[icestore] $*"; }

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

mkdir -p "$DATA"

# noVNC password
if [ -z "${VNC_PASSWORD:-}" ]; then
  if [ ! -s "$PASS_FILE" ]; then
    (
      umask 077
      head -c 48 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | cut -c1-8 > "$PASS_FILE.tmp"
    )
    mv "$PASS_FILE.tmp" "$PASS_FILE"
    log "first start: made the browser view password (.icestore-vnc-password in the data folder)."
  fi
  VNC_PASSWORD=$(cat "$PASS_FILE")
  [ -n "$VNC_PASSWORD" ] || { log "could not make the browser view password"; exit 1; }
  PASS_SHOWN=$VNC_PASSWORD
else
  PASS_SHOWN="(the one you set in VNC_PASSWORD)"
  [ "${#VNC_PASSWORD}" -le 8 ] || log "VNC_PASSWORD is longer than 8 characters; only the first 8 count."
fi
export VNC_PASSWORD

# Link used in notifications
case "${VNC_URL:-}" in
  *'[ZIMAOS-IP-ADDRESS]'*)
    if [ -n "${VNC_IP:-}" ]; then
      unset VNC_URL
    else
      VNC_URL="http://localhost:$PORT"
      export VNC_URL
      log "VNC_URL still says [ZIMAOS-IP-ADDRESS]; links in notifications use localhost."
      log "Set VNC_URL to http://<your ZimaOS IP>:$PORT in the app settings so they open on your phone."
    fi
    ;;
esac

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:$PORT/?autoconnect=true"
cred_add "VNC PASSWORD" "$PASS_SHOWN"
[ "$PASS_SHOWN" != "$VNC_PASSWORD" ] || cred_note "Also saved in the app's data folder as .icestore-vnc-password"
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${NOVNC_PORT:-7080}/" &

exec docker-entrypoint.sh "$@"
