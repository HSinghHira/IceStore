#!/bin/sh
# IceStore start script for LeafWiki (Alpine):
#   - LEAFWIKI_ADMIN_PASSWORD, LEAFWIKI_JWT_SECRET, LEAFWIKI_TOTP_ENCRYPTION_KEY:
#     values set in the app settings win; otherwise the ones in
#     /app/data/.icestore-secrets, made on the first start. The admin password
#     is only used when LeafWiki makes the first admin.
#   - LEAFWIKI_ALLOW_INSECURE defaults to true so logins work over plain http.
#   - Blank settings from ZimaOS are dropped, so upstream's defaults apply.
set -eu

DATA=${LEAFWIKI_DATA_DIR:-/app/data}
SECRETS=$DATA/.icestore-secrets
mkdir -p "$DATA"

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

rand() { head -c "$1" /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | cut -c1-"$2"; }
if [ ! -s "$SECRETS" ]; then
  (
    umask 077
    {
      echo "ADMIN_PASSWORD=$(rand 24 20)"
      echo "JWT_SECRET=$(rand 64 64)"
      echo "TOTP_KEY=$(rand 64 48)"
    } > "$SECRETS.tmp"
  )
  mv "$SECRETS.tmp" "$SECRETS"
  echo "[icestore] first start: made the admin password and secrets in data/.icestore-secrets"
fi
from_file() { sed -n "s/^$1=//p" "$SECRETS"; }
[ -n "${LEAFWIKI_ADMIN_PASSWORD:-}" ] || LEAFWIKI_ADMIN_PASSWORD=$(from_file ADMIN_PASSWORD)
[ -n "${LEAFWIKI_JWT_SECRET:-}" ] || LEAFWIKI_JWT_SECRET=$(from_file JWT_SECRET)
[ -n "${LEAFWIKI_TOTP_ENCRYPTION_KEY:-}" ] || LEAFWIKI_TOTP_ENCRYPTION_KEY=$(from_file TOTP_KEY)
[ -n "$LEAFWIKI_ADMIN_PASSWORD" ] && [ -n "$LEAFWIKI_JWT_SECRET" ] || { echo "[icestore] could not make the secrets"; exit 1; }
export LEAFWIKI_ADMIN_PASSWORD LEAFWIKI_JWT_SECRET LEAFWIKI_TOTP_ENCRYPTION_KEY
export LEAFWIKI_ALLOW_INSECURE=${LEAFWIKI_ALLOW_INSECURE:-true}

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7140"
cred_add USER "${LEAFWIKI_ADMIN_USERNAME:-admin}"
cred_add PASSWORD "$LEAFWIKI_ADMIN_PASSWORD"
cred_note "This is the first password. If you changed it in LeafWiki, use yours."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${LEAFWIKI_PORT:-8080}/" &

exec /docker-entrypoint.sh "$@"
