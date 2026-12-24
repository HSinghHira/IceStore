#!/bin/sh
# IceStore start script for Workout Tracker. Runs once per start, then hands
# over to upstream's binary.
#
#   - /data/.jwt_encryption_key: made on first start. WT_JWT_ENCRYPTION_KEY
#     set in the app settings wins and is written to the file.
#   - WT_* variables left blank in the app settings are dropped, so the
#     upstream default is used instead of an empty value.
#   - prints a CREDENTIALS box with the address and the first sign-in.
set -eu

KEY_FILE=/data/.jwt_encryption_key
log() { echo "[icestore] $*"; }

for v in $(env | sed -n 's/^\(WT_[A-Z0-9_]*\)=$/\1/p'); do
  unset "$v"
done
[ -n "${WT_JWT_ENCRYPTION_KEY_FILE:-}" ] || WT_JWT_ENCRYPTION_KEY_FILE=$KEY_FILE

if [ "$WT_JWT_ENCRYPTION_KEY_FILE" = "$KEY_FILE" ]; then
  mkdir -p /data
  umask 077
  if [ -n "${WT_JWT_ENCRYPTION_KEY:-}" ]; then
    printf '%s' "$WT_JWT_ENCRYPTION_KEY" > "$KEY_FILE.tmp"
    mv "$KEY_FILE.tmp" "$KEY_FILE"
  elif [ ! -s "$KEY_FILE" ]; then
    head -c 32 /dev/urandom | base64 | tr -d '\n' > "$KEY_FILE.tmp"
    mv "$KEY_FILE.tmp" "$KEY_FILE"
    log "first start: made this install's JWT encryption key (/data/.jwt_encryption_key)"
  fi
  umask 022
fi
unset WT_JWT_ENCRYPTION_KEY
export WT_JWT_ENCRYPTION_KEY_FILE

[ -z "${AIO_DRY_RUN:-}" ] || exit 0

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7603"
if [ ! -s /data/database.db ]; then
  cred_add USER admin
  cred_add PASSWORD admin
  cred_note "Upstream makes this admin account on the first start: change the password under Profile right away"
else
  cred_note "Sign in with your own account (the first one was admin / admin until you changed it)"
fi
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/health &

exec "$@"
