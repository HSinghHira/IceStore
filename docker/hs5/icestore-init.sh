#!/bin/sh
# IceStore start script for HS5. HS5 makes the root user once, on the first
# start, from HS5_INIT_ROOT_PASSWORD. This keeps that password in
# /metadata/icestore-secrets.env, so the CREDENTIALS box can show it on every
# start. A HS5_INIT_ROOT_PASSWORD from the app settings wins on the first
# start; later changes are made in HS5's web page.
set -eu

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /data /metadata
SECRETS=/metadata/icestore-secrets.env
umask 077
touch "$SECRETS"
if [ -n "${HS5_INIT_ROOT_PASSWORD:-}" ] && ! grep -q '^ROOT_PASSWORD=' "$SECRETS"; then
  echo "ROOT_PASSWORD=$HS5_INIT_ROOT_PASSWORD" >> "$SECRETS"
fi
ensure_secret ROOT_PASSWORD 16
umask 022
HS5_INIT_ROOT_PASSWORD=$(secret ROOT_PASSWORD)
[ -n "$HS5_INIT_ROOT_PASSWORD" ] || { log "could not make the root password"; exit 1; }
export HS5_INIT_ROOT_PASSWORD

# Empty variables from the app settings mean "use HS5's default".
for v in $(env | sed -n 's/^\(HS5_[A-Z_]*\)=$/\1/p'); do unset "$v"; done

key=${HS5_INIT_ROOT_ACCESS_KEY:-root}
cred_reset
cred_add URL "http://<your ZimaOS IP>:7456"
cred_add USER root
cred_add PASSWORD "$HS5_INIT_ROOT_PASSWORD"
cred_add "S3 ACCESS KEY" "$key"
cred_add "S3 SECRET KEY" "${HS5_INIT_ROOT_SECRET_ACCESS_KEY:-$HS5_INIT_ROOT_PASSWORD}"
cred_note "This is the password from the first start. If you changed it in HS5, use yours."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:80/ &

exec "$@"
