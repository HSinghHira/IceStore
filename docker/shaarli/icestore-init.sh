#!/bin/sh
# IceStore start script for Shaarli: hands the data and cache folders to
# nginx (php-fpm's user), prints where to go, then starts upstream's
# services. Shaarli has no default login: the first visitor fills in the
# install page (user name and password).
set -eu
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: nothing to make"
  exit 0
fi

for d in /var/www/shaarli/data /var/www/shaarli/cache; do
  mkdir -p "$d"
  [ "$(stat -c %U "$d")" = nginx ] || chown -R nginx:nginx "$d"
done

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7208"
cred_note "No default login: open the page right away and choose your user name and password on the install page."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:80/" &

exec "$@"
