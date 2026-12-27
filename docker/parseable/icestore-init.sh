#!/bin/sh
# IceStore start script for Parseable (the image's entrypoint; runs as root):
#
#   - P_PASSWORD set in the app settings wins; blank means the one in
#     /parseable/.icestore-secrets.env, made on first start (upstream's
#     default is admin / admin)
#   - P_USERNAME blank means admin
#   - stores data on the local disk in /parseable (local-store mode)
set -eu

DATA=/parseable
SECRETS=$DATA/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/data" "$DATA/staging"
umask 077
touch "$SECRETS"
if ! grep -q '^PASSWORD=' "$SECRETS"; then
  echo "PASSWORD=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')" >> "$SECRETS"
  log "made an admin password"
fi
umask 022
[ -n "${P_PASSWORD:-}" ] || P_PASSWORD=$(secret PASSWORD)
export P_PASSWORD
export P_USERNAME="${P_USERNAME:-admin}"
export P_FS_DIR="${P_FS_DIR:-$DATA/data}"
export P_STAGING_DIR="${P_STAGING_DIR:-$DATA/staging}"
export P_ADDR="${P_ADDR:-0.0.0.0:8000}"

cred_reset
cred_add URL "http://<your ZimaOS IP>:8113"
cred_add USERNAME "$P_USERNAME"
cred_add PASSWORD "$P_PASSWORD"
cred_note "Also saved in /DATA/AppData/parseable/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh &

exec /usr/bin/parseable local-store "$@"
