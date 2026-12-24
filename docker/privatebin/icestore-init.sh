#!/bin/sh
# IceStore start script for PrivateBin: give /srv/data (and the folders
# upstream's image keeps as volumes) to 65534:82, then run upstream's
# rc.local as that user, as upstream's image does.
set -eu

log() { echo "[icestore] $*"; }

mkdir -p /srv/data
if [ "$(stat -c %u /srv/data)" != "65534" ]; then
  log "giving /srv/data to 65534:82 (PrivateBin's user)"
  chown -R 65534:82 /srv/data
fi
chown 65534:82 /run /tmp /var/lib/nginx/tmp 2>/dev/null || true

# nginx and php-fpm reopen /dev/stdout and /dev/stderr; Docker hands those to
# root, so give them to PrivateBin's user before dropping to it.
chown 65534 "/proc/$$/fd/1" "/proc/$$/fd/2"

exec setpriv --reuid=65534 --regid=82 --clear-groups "$@"
