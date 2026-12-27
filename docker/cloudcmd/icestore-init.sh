#!/bin/sh
# IceStore start script for Cloud Commander (the image's entrypoint):
#
#   - turns on the login: CLOUDCMD_AUTH blank means true
#   - CLOUDCMD_PASSWORD set in the app settings wins; blank means the one in
#     /config/.icestore-secrets.env, made on first start
#   - CLOUDCMD_USERNAME blank means zima; CLOUDCMD_ROOT blank means /mnt/fs
set -eu

SECRETS=/config/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /config
umask 077
touch "$SECRETS"
ensure_secret PASSWORD 12
umask 022
[ -n "${CLOUDCMD_PASSWORD:-}" ] || CLOUDCMD_PASSWORD=$(secret PASSWORD)
export CLOUDCMD_PASSWORD
export CLOUDCMD_USERNAME="${CLOUDCMD_USERNAME:-zima}"
export CLOUDCMD_AUTH="${CLOUDCMD_AUTH:-true}"
export CLOUDCMD_ROOT="${CLOUDCMD_ROOT:-/mnt/fs}"

cred_reset
cred_add URL "http://<your ZimaOS IP>:8112"
cred_add USERNAME "$CLOUDCMD_USERNAME"
cred_add PASSWORD "$CLOUDCMD_PASSWORD"
cred_note "Also saved in /DATA/AppData/cloudcmd/config/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh &

exec /usr/src/cloudcmd/bin/cloudcmd.js "$@"
