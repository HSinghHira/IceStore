#!/bin/sh
# IceStore start script for Razzia. Runs as root, once per start:
#
#   - MANAGER_PASSWORD: set in the app settings wins; blank means the one in
#     /app/config/.manager_password, made on first start. Upstream locks the
#     manager page while it is empty.
#   - JWT_SECRET: set in the app settings wins (32 or more characters);
#     blank means the one in /app/config/.jwt_secret, so manager sign-ins
#     last across restarts.
#
# Then upstream's command runs, unchanged (s6 starts nginx and the socket
# server, which apply PUID/PGID to the config folder).
set -eu

CONFIG=${CONFIG_DIR:-/app/config}
PASS_FILE=$CONFIG/.manager_password
JWT_FILE=$CONFIG/.jwt_secret
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

rand() { head -c "$1" /dev/urandom | od -An -tx1 | tr -d ' \n'; }

# keep <file> <bytes>: print the file's value, making it first when missing.
keep() {
  if [ ! -s "$1" ]; then
    rand "$2" > "$1.tmp"
    mv "$1.tmp" "$1"
    log "first start: made $(basename "$1") in the config folder." >&2
  fi
  cat "$1"
}

mkdir -p "$CONFIG"
umask 077

PASSWORD_SET=
if [ -n "${MANAGER_PASSWORD:-}" ]; then
  PASSWORD_SET=1
else
  MANAGER_PASSWORD=$(keep "$PASS_FILE" 10)
fi

if [ -n "${JWT_SECRET:-}" ] && [ "${#JWT_SECRET}" -lt 32 ]; then
  log "JWT_SECRET is shorter than 32 characters, so Razzia would ignore it; using the one in the config folder instead."
  JWT_SECRET=
fi
[ -n "${JWT_SECRET:-}" ] || JWT_SECRET=$(keep "$JWT_FILE" 32)

export MANAGER_PASSWORD JWT_SECRET
umask 022

cred_reset
cred_add URL "http://<your ZimaOS IP>:7348/manager"
cred_add PASSWORD "$MANAGER_PASSWORD"
if [ -z "$PASSWORD_SET" ]; then
  cred_note "Also saved in /DATA/AppData/razzia/config/.manager_password"
  cred_note "To pick your own, set MANAGER_PASSWORD in the app settings."
fi
cred_note "Players join at http://<your ZimaOS IP>:7348 with the game PIN."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/ &

exec "$@"
