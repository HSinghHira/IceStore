#!/bin/sh
# IceStore start script for Transmute. Makes sure /app/data/.auth_secret_key
# holds the key that signs sign-in tokens, then hands over to upstream's
# entrypoint (Xvfb plus the API).
#
#   - AUTH_SECRET_KEY set (from the app settings): that key is used and
#     written to the file.
#   - AUTH_SECRET_KEY blank or missing: the key already in the file is used,
#     or a new random one is made on first start.
set -eu

DATA=/app/data
KEY_FILE=$DATA/.auth_secret_key
log() { echo "[icestore] $*"; }

mkdir -p "$DATA"
(
  umask 077
  if [ -n "${AUTH_SECRET_KEY:-}" ]; then
    if [ -s "$KEY_FILE" ] && [ "$(cat "$KEY_FILE")" != "$AUTH_SECRET_KEY" ]; then
      log "AUTH_SECRET_KEY differs from the key used before; everyone signs in again once."
      cp "$KEY_FILE" "$KEY_FILE.previous"
    fi
    printf '%s' "$AUTH_SECRET_KEY" > "$KEY_FILE.tmp"
    mv "$KEY_FILE.tmp" "$KEY_FILE"
  elif [ ! -s "$KEY_FILE" ]; then
    head -c 48 /dev/urandom | base64 | tr -d '\n' > "$KEY_FILE.tmp"
    mv "$KEY_FILE.tmp" "$KEY_FILE"
    log "first start: made this install's sign-in key in the data folder (.auth_secret_key)."
  fi
)

AUTH_SECRET_KEY="$(cat "$KEY_FILE")"
export AUTH_SECRET_KEY

exec /bin/bash /app/entrypoint.sh "$@"
