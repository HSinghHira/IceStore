#!/bin/sh
# IceStore start script for VeraCrypt. Upstream refuses to start while
# UI_PASSWORD is blank or its example value change-me, and makes no password
# itself. This script fills one in, then runs upstream's command.
#
#   - UI_USERNAME blank or missing: admin.
#   - UI_PASSWORD set (and not change-me): used as is. Blank, missing or
#     change-me: the password in /data/password.txt, made on first start and
#     shown in the log.
#   - VC_EXTRA and ALLOW_HTTP blank: upstream's defaults (none / false).
set -eu

DATA=/data
PASS_FILE=$DATA/password.txt
log() { echo "[icestore] $*"; }

save() {
  printf '%s' "$2" > "$1.tmp"
  mv "$1.tmp" "$1"
}

random_hex() {
  head -c "$1" /dev/urandom | od -An -tx1 | tr -d ' \n'
}

umask 077
mkdir -p "$DATA" /vaults /mnt/vc || { log "cannot create the app's folders"; exit 1; }
touch "$DATA/.icestore-write-test" 2>/dev/null || { log "cannot write to $DATA; check the app's data folder"; exit 1; }
rm -f "$DATA/.icestore-write-test"

[ -n "${UI_USERNAME:-}" ] || UI_USERNAME=admin
[ -n "${VC_EXTRA:-}" ] || unset VC_EXTRA
[ -n "${ALLOW_HTTP:-}" ] || unset ALLOW_HTTP

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7331"
cred_add USERNAME "$UI_USERNAME"

case ${UI_PASSWORD:-} in
  ""|change-me)
    if [ ! -s "$PASS_FILE" ]; then
      save "$PASS_FILE" "$(random_hex 12)"
      log "first start: made a random login password (password.txt in the data folder)."
    fi
    UI_PASSWORD=$(cat "$PASS_FILE")
    cred_add PASSWORD "$UI_PASSWORD"
    cred_note "Also saved in /DATA/AppData/veracrypt/data/password.txt"
    ;;
  *) cred_add PASSWORD "$UI_PASSWORD" ;;
esac
cred_note "Put volume files in /DATA/vera-vaults; mounted volumes show in Files under vera-drives."

# Files only shows mounted volumes when /mnt/vc is a shared mount.
if command -v findmnt >/dev/null 2>&1; then
  prop=$(findmnt -n -o PROPAGATION -T /mnt/vc 2>/dev/null || true)
  case $prop in
    *shared*) ;;
    *) log "/mnt/vc is not a shared mount ($prop): mounted volumes will not show in Files. See the app page for the SSH install." ;;
  esac
fi

export UI_USERNAME UI_PASSWORD

/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8097/icon.svg" &

exec "$@"
