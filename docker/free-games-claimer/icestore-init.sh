#!/bin/sh
# IceStore start script for free-games-claimer-remaster (Debian, root; the
# upstream entrypoint drops to PUID:PGID and chowns /fgc/data itself).
#
#   - Settings left blank in ZimaOS are dropped, so upstream's defaults apply.
#   - The setup page (dashboard.py, started by icestore-run) is on port 7080,
#     published as 7144. Upstream's noVNC moves to 7081 inside the container
#     and is reached only through the page, after its password.
#   - DASHBOARD_PASSWORD set: the page password. Blank: the one in
#     /fgc/data/.icestore-password, made on the first start and shown in the
#     CREDENTIALS banner.
#   - VNC_PASSWORD set: used as is. Blank: the one in
#     /fgc/data/.icestore-vnc-password, made on the first start (8 characters,
#     TurboVNC only reads 8). The page fills it in, so nobody types it.
#   - Browser width and height saved on the page are applied here, before
#     the screen starts. The page's other settings are applied by icestore-run
#     each time it starts the bot.
#   - VNC_URL (the link in notifications) still holding [ZIMAOS-IP-ADDRESS]:
#     replaced by http://localhost:7144, with a log line saying how to fix it.
set -eu

PORT=7144
DATA=/fgc/data
LIB=/usr/local/lib/icestore
VNC_PASS_FILE=$DATA/.icestore-vnc-password
PAGE_PASS_FILE=$DATA/.icestore-password
log() { echo "[icestore] $*"; }

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

mkdir -p "$DATA"

# make_secret FILE LENGTH: a random password kept in FILE, made once.
make_secret() {
  if [ ! -s "$1" ]; then
    (
      umask 077
      head -c 48 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | cut -c1-"$2" > "$1.tmp"
    )
    mv "$1.tmp" "$1"
    log "first start: made $(basename "$1") in the data folder." >&2
  fi
  cat "$1"
}

# noVNC password (filled in by the page)
if [ -z "${VNC_PASSWORD:-}" ]; then
  VNC_PASSWORD=$(make_secret "$VNC_PASS_FILE" 8)
  [ -n "$VNC_PASSWORD" ] || { log "could not make the browser view password"; exit 1; }
else
  [ "${#VNC_PASSWORD}" -le 8 ] || log "VNC_PASSWORD is longer than 8 characters; only the first 8 count."
fi
export VNC_PASSWORD

# Setup page password
if [ -z "${DASHBOARD_PASSWORD:-}" ]; then
  PAGE_PASS=$(make_secret "$PAGE_PASS_FILE" 16)
  [ -n "$PAGE_PASS" ] || { log "could not make the setup page password"; exit 1; }
  PAGE_SHOWN=$PAGE_PASS
else
  PAGE_SHOWN="(the one you set in DASHBOARD_PASSWORD)"
fi

# noVNC behind the page
NOVNC_PORT=7081
export NOVNC_PORT

# Screen size saved on the page
eval "$(python3 "$LIB/dashboard.py" env WIDTH HEIGHT)" || log "could not read the page's settings; using the app settings."

# Link used in notifications
case "${VNC_URL:-}" in
  *'[ZIMAOS-IP-ADDRESS]'*)
    if [ -n "${VNC_IP:-}" ]; then
      unset VNC_URL
    else
      VNC_URL="http://localhost:$PORT"
      export VNC_URL
      log "VNC_URL still says [ZIMAOS-IP-ADDRESS]; links in notifications use localhost."
      log "Set it on the setup page (Notifications) to http://<your ZimaOS IP>:$PORT so they open on your phone."
    fi
    ;;
esac

LOG_TAG=icestore
. "$LIB/lib.sh"
cred_reset
cred_add URL "http://<your ZimaOS IP>:$PORT"
cred_add PASSWORD "$PAGE_SHOWN"
[ -n "${DASHBOARD_PASSWORD:-}" ] || cred_note "Also saved in the app's data folder as .icestore-password"
cred_note "Store sign-ins, the schedule and notifications are set on that page."
"$LIB/credentials.sh" "http://127.0.0.1:7080/healthz" &

exec docker-entrypoint.sh "$@"
