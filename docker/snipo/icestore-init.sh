#!/bin/sh
# IceStore start script for Snipo (Alpine, root):
#   - SNIPO_MASTER_PASSWORD (or SNIPO_MASTER_PASSWORD_HASH), SNIPO_SESSION_SECRET
#     and SNIPO_ENCRYPTION_SALT: values set in the app settings win; otherwise
#     the ones in /data/.icestore-secrets, made on the first start. Never change
#     the salt afterwards.
#   - Blank settings from ZimaOS are dropped, so upstream's defaults apply.
set -eu

SECRETS=/data/.icestore-secrets
mkdir -p /data

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

if [ ! -s "$SECRETS" ]; then
  (
    umask 077
    {
      echo "PASSWORD=$(head -c 24 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | cut -c1-20)"
      echo "SESSION_SECRET=$(head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n')"
      echo "ENCRYPTION_SALT=$(head -c 32 /dev/urandom | base64 | tr -d '\n')"
    } > "$SECRETS.tmp"
  )
  mv "$SECRETS.tmp" "$SECRETS"
  echo "[icestore] first start: made the password and secrets in /data/.icestore-secrets"
fi
from_file() { sed -n "s/^$1=//p" "$SECRETS"; }
[ -n "${SNIPO_SESSION_SECRET:-}" ] || SNIPO_SESSION_SECRET=$(from_file SESSION_SECRET)
[ -n "${SNIPO_ENCRYPTION_SALT:-}" ] || SNIPO_ENCRYPTION_SALT=$(from_file ENCRYPTION_SALT)
export SNIPO_SESSION_SECRET SNIPO_ENCRYPTION_SALT

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7142"
if [ -z "${SNIPO_MASTER_PASSWORD:-}" ] && [ -z "${SNIPO_MASTER_PASSWORD_HASH:-}" ]; then
  SNIPO_MASTER_PASSWORD=$(from_file PASSWORD)
  export SNIPO_MASTER_PASSWORD
  cred_add PASSWORD "$SNIPO_MASTER_PASSWORD"
elif [ -n "${SNIPO_MASTER_PASSWORD:-}" ]; then
  cred_add PASSWORD "$SNIPO_MASTER_PASSWORD"
else
  cred_note "You set the password as a hash (SNIPO_MASTER_PASSWORD_HASH), so it can't be shown here."
fi
[ -n "$SNIPO_SESSION_SECRET" ] && { [ -n "${SNIPO_MASTER_PASSWORD:-}" ] || [ -n "${SNIPO_MASTER_PASSWORD_HASH:-}" ]; } || { echo "[icestore] could not make the secrets"; exit 1; }
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${SNIPO_PORT:-8080}/" &

exec "$@"
