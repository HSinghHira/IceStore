#!/bin/sh
# IceStore start script for Arcane. Upstream refuses to start without
# ARCANE_ENCRYPTION_KEY and makes its first admin (arcane) with a password it
# prints once. This script gives each install its own of both, kept in
# /app/data/.icestore/:
#
#   - Variable set in the app settings: that value is used and saved.
#   - Blank or missing: the saved value, or a new random one on first start.
#
# The admin password only matters until the admin account exists; change it
# in Arcane afterwards. Then it starts upstream's server.
set -eu

DIR=/app/data/.icestore
log() { echo "[icestore] $*"; }

mkdir -p "$DIR"
umask 077

# keep NAME FILE BYTES [PREFIX]: use $NAME when set (and save it), else the
# file, else make PREFIX + random hex.
keep() {
  eval "val=\${$1:-}"
  if [ -n "$val" ]; then
    if [ -s "$2" ] && [ "$(cat "$2")" != "$val" ]; then
      cp "$2" "$2.previous"
      log "$1 differs from the saved one; using $1 (old value kept in $(basename "$2").previous)."
    fi
    printf '%s' "$val" > "$2.tmp"
    mv "$2.tmp" "$2"
  elif [ ! -s "$2" ]; then
    { printf '%s' "${4:-}"; head -c "$3" /dev/urandom | od -An -tx1 | tr -d ' \n'; } > "$2.tmp"
    mv "$2.tmp" "$2"
    log "first start: made $1 ($(basename "$2") in the data folder). Back it up with the rest of the folder."
  fi
  export "$1=$(cat "$2")"
}

keep ARCANE_ENCRYPTION_KEY "$DIR/encryption_key" 32
# Arcane wants 12+ characters with an upper and lower case letter, a number
# and a symbol; the "Ic-" prefix gives the upper case letter and the symbol.
keep ARCANE_DEFAULT_ADMIN_PASSWORD "$DIR/admin_password" 10 Ic-
umask 022

[ -n "${ARCANE_DEFAULT_ADMIN_USERNAME:-}" ] || export ARCANE_DEFAULT_ADMIN_USERNAME=arcane

# CREDENTIALS banner (docker/_common).
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7302"
cred_add USERNAME "$ARCANE_DEFAULT_ADMIN_USERNAME"
cred_add PASSWORD "$ARCANE_DEFAULT_ADMIN_PASSWORD"
cred_note "This is the first admin login. If you changed the password in Arcane, use your new one."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${ARCANE_PORT:-3552}/" &

exec "$@"
