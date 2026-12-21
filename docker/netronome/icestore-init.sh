#!/bin/sh
# IceStore start script for Netronome. Makes sure /data/.session_secret holds
# the secret that signs sign-in sessions, then hands over to upstream's
# entrypoint (tini + netronome).
#
#   - NETRONOME__SESSION_SECRET set (from the app settings): that secret is
#     used and written to the file.
#   - blank or missing: the secret already in the file is used, or a new
#     random one is made on first start.
set -eu

DATA=/data
KEY_FILE=$DATA/.session_secret
log() { echo "[icestore] $*"; }

mkdir -p "$DATA"
cd "$DATA"
(
  umask 077
  if [ -n "${NETRONOME__SESSION_SECRET:-}" ]; then
    if [ -s "$KEY_FILE" ] && [ "$(cat "$KEY_FILE")" != "$NETRONOME__SESSION_SECRET" ]; then
      log "NETRONOME__SESSION_SECRET differs from the secret used before; everyone signs in again once."
      cp "$KEY_FILE" "$KEY_FILE.previous"
    fi
    printf '%s' "$NETRONOME__SESSION_SECRET" > "$KEY_FILE.tmp"
    mv "$KEY_FILE.tmp" "$KEY_FILE"
  elif [ ! -s "$KEY_FILE" ]; then
    head -c 32 /dev/urandom | base64 | tr -d '\n' > "$KEY_FILE.tmp"
    mv "$KEY_FILE.tmp" "$KEY_FILE"
    log "first start: made this install's session secret in the data folder (.session_secret)."
  fi
)

NETRONOME__SESSION_SECRET="$(cat "$KEY_FILE")"
export NETRONOME__SESSION_SECRET

# ZimaOS passes settings someone left empty as empty strings; Netronome
# ignores empty NETRONOME__ values (except the Tailscale auth key), so they
# fall back to its defaults.
exec /sbin/tini -- netronome "$@"
