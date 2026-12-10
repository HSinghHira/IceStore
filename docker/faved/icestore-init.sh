#!/bin/sh
# IceStore start script for Faved.
#
#   - Makes /var/www/html/storage (and its img folder) and gives it to
#     www-data, so the SQLite database and preview images can be saved.
#   - The first visitor sets up the database and can then make the user that
#     turns on sign-in.
set -eu

STORAGE=${ICESTORE_DATA:-/var/www/html/storage}
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

mkdir -p "$STORAGE/img"

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: storage=$STORAGE"
  exit 0
fi

chown -R www-data:www-data "$STORAGE"

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7232"
cred_note "No password yet: open the app now, set it up, then make your user"
cred_note "in Settings so sign-in is turned on."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1/" &

exec "$@"
