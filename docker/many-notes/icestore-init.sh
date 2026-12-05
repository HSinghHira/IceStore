#!/bin/sh
# IceStore start script for Many Notes. Runs as root, then becomes www-data:
#
#   - APP_KEY and REVERB_APP_SECRET: a value set in the app settings wins;
#     otherwise the one in database/sqlite/.icestore-secrets, made on the
#     first start. Never change APP_KEY afterwards: sessions and anything
#     Laravel encrypted are tied to it.
#   - The bind folders ZimaOS makes are root-owned; they are given to
#     www-data (uid 33), the user upstream runs as.
#   - An empty SQLite database is made when there is none, so upstream's
#     migration step finds one.
set -eu

APP=/var/www/html
DB_DIR=$APP/database/sqlite
SECRETS=$DB_DIR/.icestore-secrets

mkdir -p "$DB_DIR" "$APP/storage/app/private" "$APP/typesense"
for d in "$DB_DIR" "$APP/storage/app/private" "$APP/typesense"; do
  [ "$(stat -c %u "$d")" = 33 ] || chown -R www-data:www-data "$d"
done

if [ ! -s "$SECRETS" ]; then
  (
    umask 077
    printf 'APP_KEY=base64:%s\nREVERB_APP_SECRET=%s\n' \
      "$(head -c 32 /dev/urandom | base64 | tr -d '\n')" \
      "$(head -c 24 /dev/urandom | base64 | tr -dc 'A-Za-z0-9')" > "$SECRETS.tmp"
  )
  mv "$SECRETS.tmp" "$SECRETS"
  echo "[icestore] first start: made APP_KEY and REVERB_APP_SECRET in database/sqlite/.icestore-secrets"
fi
chown www-data:www-data "$SECRETS"
[ -n "${APP_KEY:-}" ] || APP_KEY=$(sed -n 's/^APP_KEY=//p' "$SECRETS")
[ -n "${REVERB_APP_SECRET:-}" ] || REVERB_APP_SECRET=$(sed -n 's/^REVERB_APP_SECRET=//p' "$SECRETS")
[ -n "$APP_KEY" ] && [ -n "$REVERB_APP_SECRET" ] || { echo "[icestore] could not make APP_KEY"; exit 1; }
export APP_KEY REVERB_APP_SECRET

if [ ! -e "$DB_DIR/database.sqlite" ]; then
  touch "$DB_DIR/database.sqlite"
  chown www-data:www-data "$DB_DIR/database.sqlite"
fi

# Blank settings from ZimaOS mean "use the default": drop them, so .env and
# upstream's defaults apply.
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7118"
cred_note "No default login: open the page and register. The first account becomes the admin."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/healthcheck &

# php-fpm and nginx reopen /dev/stderr; Docker gave fd 1 and 2 to root.
chown www-data "/proc/$$/fd/1" "/proc/$$/fd/2"
exec setpriv --reuid=www-data --regid=www-data --init-groups \
  docker-php-serversideup-entrypoint "$@"
