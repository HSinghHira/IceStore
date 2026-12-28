#!/bin/sh
# IceStore start script for Vixipy. Runs as root, once per start:
#   - VIXIPY_SECRET_KEY: the value from the app settings, else the one saved in
#     /vixipy/instance/.icestore-secret-key (made on the first start), so
#     sign-ins and settings cookies survive restarts.
#   - Every blank variable is dropped, so Vixipy uses its default.
# Then Vixipy runs as the unprivileged vixipy user.
set -eu

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

INST=/vixipy/instance
mkdir -p "$INST"
KEY_FILE=$INST/.icestore-secret-key
if [ -z "${VIXIPY_SECRET_KEY:-}" ]; then
  if [ ! -s "$KEY_FILE" ]; then
    umask 077
    head -c 48 /dev/urandom | base64 | tr -d '\n' > "$KEY_FILE"
    umask 022
    log "first start: made the session secret (saved in the instance folder)"
  fi
  VIXIPY_SECRET_KEY=$(cat "$KEY_FILE")
fi
export VIXIPY_SECRET_KEY
chown -R vixipy:vixipy "$INST"

cd /vixipy
[ "$#" -gt 0 ] || set -- python -m vixipy --bind ":${VIXIPY_PORT:-8000}"
exec su-exec vixipy "$@"
