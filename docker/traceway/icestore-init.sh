#!/bin/sh
# IceStore start script for Traceway. Traceway signs every login with
# JWT_SECRET and has no default, so this script gives each install its own:
#
#   - JWT_SECRET set (from the app settings): used, and written to the file.
#   - Blank or missing: the secret in /data/.jwt_secret, or a new random one
#     on first start. Changing it signs everyone out.
set -eu

DATA=/data
SECRET_FILE=$DATA/.jwt_secret
log() { echo "[icestore] $*"; }

mkdir -p "$DATA"
umask 077

if [ -n "${JWT_SECRET:-}" ]; then
  if [ -s "$SECRET_FILE" ] && [ "$(cat "$SECRET_FILE")" != "$JWT_SECRET" ]; then
    log "JWT_SECRET from the app settings differs from the saved one; using JWT_SECRET (everyone signs in again)."
  fi
  printf '%s' "$JWT_SECRET" > "$SECRET_FILE.tmp"
  mv "$SECRET_FILE.tmp" "$SECRET_FILE"
elif [ ! -s "$SECRET_FILE" ]; then
  head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$SECRET_FILE.tmp"
  mv "$SECRET_FILE.tmp" "$SECRET_FILE"
  log "first start: made this install's JWT secret (.jwt_secret in the data folder)."
fi
JWT_SECRET=$(cat "$SECRET_FILE")
export JWT_SECRET
umask 022

# CREDENTIALS banner (docker/_common).
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7270"
if [ -s "$DATA/traceway.db" ]; then
  cred_note "Sign in with the account you made. Sign-up closes after the first one."
else
  cred_add "SIGN UP" "http://<your ZimaOS IP>:7270/register"
  cred_note "Make your account there first. The first account owns the instance; sign-up closes after it."
fi
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:80/health" &

exec "$@"
