#!/bin/sh
# IceStore start script for Tugtainer. Upstream refuses to start without
# AGENT_SECRET and makes a new JWT_SECRET_KEY on every start (everyone signs in
# again after a restart). This script makes both once per install, keeps them
# in /tugtainer/icestore, and then starts upstream's entrypoint.
#
#   - AGENT_SECRET set (app settings): used as is. Blank: /tugtainer/icestore/agent_secret.
#   - JWT_SECRET_KEY set: used as is. Blank: /tugtainer/icestore/jwt_secret.
# The password itself is set in the web page with the one-time setup code that
# Tugtainer writes to this log on first start.
set -eu

STATE=/tugtainer/icestore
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

[ -n "${AGENT_SECRET:-}" ] || AGENT_SECRET=$(keep agent_secret 48)
[ -n "${JWT_SECRET_KEY:-}" ] || JWT_SECRET_KEY=$(keep jwt_secret 64)
export AGENT_SECRET JWT_SECRET_KEY

# ---- CREDENTIALS banner (docker/_common) ----
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7368"
if [ -s /tugtainer/password_hash ]; then
  cred_note "Sign in with the password you set."
else
  cred_note "First start: look below in this log for the one-time setup code."
  cred_note "Open Tugtainer within 5 minutes and set your password with it."
  cred_note "Code ran out? Restart the app for a new one."
fi
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8000/api/public/health" &

exec "$@"
