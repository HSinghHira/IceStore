#!/bin/sh
# IceStore start script for Dockpeek. Upstream needs SECRET_KEY, USERNAME and
# PASSWORD set by hand, and its examples use admin/admin. This script makes a
# secret key and a password per install, keeps them in /data/icestore, shows
# the login in the CREDENTIALS banner, and then starts upstream's gunicorn.
#
#   - SECRET_KEY set (app settings): used as is. Blank: /data/icestore/secret_key.
#   - PASSWORD set: used as is. Blank: /data/icestore/password, made on first start.
#   - USERNAME blank: admin.
# Dockpeek reads the login from the environment on every start, so a new
# PASSWORD in the app settings takes effect at the next start.
set -eu

STATE=/data/icestore
log() { echo "[icestore] $*" >&2; }

mkdir -p "$STATE"
umask 077

rand() { tr -dc 'A-Za-z0-9' < /dev/urandom | head -c "$1"; }

keep() { # keep <file> <length>: print the file, making it first if missing
  if [ ! -s "$STATE/$1" ]; then
    rand "$2" > "$STATE/$1.tmp"
    mv "$STATE/$1.tmp" "$STATE/$1"
    log "first start: made $STATE/$1"
  fi
  cat "$STATE/$1"
}

[ -n "${SECRET_KEY:-}" ] || SECRET_KEY=$(keep secret_key 64)
[ -n "${USERNAME:-}" ] || USERNAME=admin
PASSWORD_SET=${PASSWORD:-}
[ -n "$PASSWORD_SET" ] || PASSWORD=$(keep password 20)
export SECRET_KEY USERNAME PASSWORD

# ---- CREDENTIALS banner (docker/_common) ----
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7354"
case "${DISABLE_AUTH:-}" in
  true|True|TRUE|1|yes)
    cred_note "Sign-in is off (DISABLE_AUTH). Keep Dockpeek behind a proxy that asks for one." ;;
  *)
    cred_add USERNAME "$USERNAME"
    if [ -z "$PASSWORD_SET" ]; then
      cred_add PASSWORD "$PASSWORD"
      cred_note "Also saved in /DATA/AppData/dockpeek/data/icestore/password"
    else
      cred_note "Sign in with the PASSWORD from the app settings."
    fi ;;
esac
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${PORT:-8000}/health" &

exec "$@"
