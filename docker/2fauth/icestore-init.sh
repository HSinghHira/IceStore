#!/bin/sh
# IceStore start script for 2FAuth. Runs as root, then becomes user 1000,
# the user upstream's image runs as.
#
#   - APP_KEY: a value set in the app settings wins; otherwise the one in
#     /2fauth/icestore/secrets.env, made on the first start. Never change it
#     afterwards: every saved 2FA secret is encrypted with it.
#   - APP_URL still holding [ZIMAOS-IP-ADDRESS] is dropped (upstream's
#     default is used), so the app still starts; set it for WebAuthn.
#   - The bind folder ZimaOS makes is root-owned; it is given to 1000.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/2fauth/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done
case ${APP_URL:-} in
  *ZIMAOS-IP-ADDRESS*)
    log "APP_URL still has [ZIMAOS-IP-ADDRESS]: set it to http://<your ZimaOS IP>:7195 (needed for security keys / WebAuthn)"
    unset APP_URL ;;
esac

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
if ! grep -q '^APP_KEY=' "$SECRETS"; then
  echo "APP_KEY=base64:$(head -c 32 /dev/urandom | base64 | tr -d '\n')" >> "$SECRETS"
  log "first start: made APP_KEY in icestore/secrets.env"
fi
[ -n "${APP_KEY:-}" ] || APP_KEY=$(secret APP_KEY)
case $APP_KEY in base64:?*) ;; *) [ ${#APP_KEY} -ge 32 ] || { log "could not make APP_KEY"; exit 1; } ;; esac
export APP_KEY

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: APP_KEY length ${#APP_KEY}, APP_URL=${APP_URL:-<default>}"
  exit 0
fi

# Upstream's data folder: SQLite database, storage and the OAuth keys.
[ "$(stat -c %u /2fauth)" = 1000 ] || chown -R 1000:1000 /2fauth
chown -R 0:0 "$DATA"

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7195"
cred_note "No default login: open the page and register. The first account becomes the admin; then turn off registration in Settings."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8000/up &

# php-fpm and nginx reopen /dev/stderr; Docker gave fd 1 and 2 to root.
chown 1000 "/proc/$$/fd/1" "/proc/$$/fd/2"
exec setpriv --reuid=1000 --regid=1000 --clear-groups "$@"
