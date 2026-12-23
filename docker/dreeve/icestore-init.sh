#!/bin/sh
# IceStore start script for Dreeve. Runs as root, once per start:
#
#   - APP_SECRET: yours if set, else one made on the first start.
#   - the admin password: ADMIN_PASSWORD_HASH if you set one; otherwise
#     ADMIN_PASSWORD, or one made on the first start, hashed with bcrypt.
#     Made values are kept in /var/www/storage/icestore-secrets.env.
#   - APP_URL: while it still holds the [ZIMAOS-IP-ADDRESS] placeholder,
#     http://localhost:7932 is used instead and a message says so.
#
# Then supervisord starts the web app and the background daemon.
set -eu

STORAGE=/var/www/storage
SECRETS=$STORAGE/icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$STORAGE/database" "$STORAGE/files" /var/www/build /var/www/watch /var/www/backups
(umask 077; touch "$SECRETS")

ensure_secret APP_SECRET_GEN 32
ensure_secret ADMIN_PASSWORD_GEN 12
[ -n "${APP_SECRET:-}" ] || APP_SECRET=$(secret APP_SECRET_GEN)
export APP_SECRET

ADMIN_USERNAME=${ADMIN_USERNAME:-admin}
export ADMIN_USERNAME
if [ -n "${ADMIN_PASSWORD_HASH:-}" ]; then
  PASS_SHOWN="(your ADMIN_PASSWORD_HASH)"
else
  PASS=${ADMIN_PASSWORD:-}
  [ -n "$PASS" ] || PASS=$(secret ADMIN_PASSWORD_GEN)
  [ -n "$PASS" ] || { log "could not make the admin password"; exit 1; }
  ADMIN_PASSWORD_HASH=$(PASS="$PASS" php -r 'echo password_hash(getenv("PASS"), PASSWORD_BCRYPT);')
  PASS_SHOWN=$PASS
fi
export ADMIN_PASSWORD_HASH
unset ADMIN_PASSWORD PASS

case ${APP_URL:-} in
  ''|*'[ZIMAOS-IP-ADDRESS]'*)
    log "APP_URL still holds [ZIMAOS-IP-ADDRESS]; using http://localhost:7932."
    log "Set APP_URL to http://<your ZimaOS IP>:7932 in the app settings so links and Strava sign-in work from other devices."
    APP_URL=http://localhost:7932 ;;
esac
export APP_URL

# Upstream reads these without a default when unset.
export IMPORT_MODE=${IMPORT_MODE:-files}
export TRUSTED_PROXIES=${TRUSTED_PROXIES-private_ranges}

cred_reset
cred_add URL "$(cred_url "$APP_URL")"
cred_add "ADMIN PAGE" "$(cred_url "$APP_URL")/admin"
cred_add USER "$ADMIN_USERNAME"
cred_add PASSWORD "$PASS_SHOWN"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/ &

exec "$@"
