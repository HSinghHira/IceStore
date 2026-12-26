#!/bin/bash
# IceStore start script for DreamFactory. Runs as root on every start,
# then hands over to upstream's /docker-entrypoint.sh:
#
#   - storage/icestore-secrets.env: the Laravel APP_KEY (it encrypts the
#     service credentials you save) and the first admin's password, made
#     on first start. Upstream otherwise makes a new APP_KEY inside the
#     container, which is lost when the app is updated.
#   - the SQLite system database lives in storage/databases/.
#   - ADMIN_EMAIL / ADMIN_PASSWORD: upstream creates that admin on start
#     if it is missing. A blank ADMIN_PASSWORD uses the made one; it is
#     shown in the CREDENTIALS box in the log.
#   - blank variables are dropped, so DreamFactory uses its defaults.
set -euo pipefail

STORAGE=/opt/dreamfactory/storage
SECRETS=$STORAGE/icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$STORAGE/databases"
umask 077
touch "$SECRETS"
if ! grep -q '^APP_KEY=' "$SECRETS"; then
  echo "APP_KEY=base64:$(openssl rand -base64 32)" >> "$SECRETS"
fi
ensure_secret ADMIN_PASSWORD 12
umask 022

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

export APP_KEY=$(secret APP_KEY)
export DB_DRIVER=sqlite DB_CONNECTION=sqlite
export DB_DATABASE=${DB_DATABASE:-$STORAGE/databases/dreamfactory.sqlite}
export ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
export ADMIN_PASSWORD=${ADMIN_PASSWORD:-$(secret ADMIN_PASSWORD)}
export SERVERNAME=${SERVERNAME:-_}

cred_reset
cred_add URL "$(cred_url "${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7499}")"
cred_add EMAIL "$ADMIN_EMAIL"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "This is the first admin, made for your install. Change the password in DreamFactory under your profile."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1/ &

exec "$@"
