#!/bin/sh
# IceStore start script for Chhoto URL (Alpine, runs as root):
#
#   - CHHOTO_PASSWORD, CHHOTO_API_KEY and CHHOTO_SESSION_MASTER_KEY: a value
#     set in the app settings wins; otherwise the one in /data/.icestore-secrets,
#     made on the first start. The password is shown in the CREDENTIALS
#     banner on every start.
#   - Blank settings from ZimaOS are dropped, so upstream's defaults apply.
set -eu

DATA=/data
SECRETS=$DATA/.icestore-secrets
mkdir -p "$DATA"

rand() { head -c "$1" /dev/urandom | base64 | tr -d '\n=' | tr '+/' '-_'; }

if [ ! -s "$SECRETS" ]; then
  (
    umask 077
    {
      echo "PASSWORD=$(rand 18 | tr -d -- '-_' | cut -c1-20)"
      echo "API_KEY=$(rand 64)"
      echo "SESSION_KEY=$(rand 64)"
    } > "$SECRETS.tmp"
  )
  mv "$SECRETS.tmp" "$SECRETS"
  echo "[icestore] first start: made the admin password, API key and session key in /data/.icestore-secrets"
fi
from_file() { sed -n "s/^$1=//p" "$SECRETS"; }
[ -n "${CHHOTO_PASSWORD:-}" ] || CHHOTO_PASSWORD=$(from_file PASSWORD)
[ -n "${CHHOTO_API_KEY:-}" ] || CHHOTO_API_KEY=$(from_file API_KEY)
[ -n "${CHHOTO_SESSION_MASTER_KEY:-}" ] || CHHOTO_SESSION_MASTER_KEY=$(from_file SESSION_KEY)
[ -n "$CHHOTO_PASSWORD" ] && [ -n "$CHHOTO_API_KEY" ] || { echo "[icestore] could not make the admin password"; exit 1; }
export CHHOTO_PASSWORD CHHOTO_API_KEY CHHOTO_SESSION_MASTER_KEY

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7120"
if [ -n "${CHHOTO_PASSWORD_HASH_ALGORITHM:-}" ]; then
  cred_note "You set the password as a hash (CHHOTO_PASSWORD), so it can't be shown here."
else
  cred_add PASSWORD "$CHHOTO_PASSWORD"
fi
cred_note "API key: in /data/.icestore-secrets (API_KEY=...)."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:1729/healthz &

exec "$@"
