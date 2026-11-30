#!/bin/sh
# IceStore start script for Yamtrack. Makes this install's SECRET once and
# keeps it in the db folder, points Yamtrack at the Redis inside this
# container, then hands over to upstream's entrypoint (migrations, then
# supervisord with nginx, gunicorn, celery and Redis).
#   - A SECRET set in the app settings is used and saved.
#   - Blank or missing: the saved one is used, or a new one is made.
set -eu

DIR=/yamtrack/db
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

# ZimaOS passes settings left empty as empty strings; Yamtrack would read
# them as set (an empty API key, an empty URL list), so drop them.
for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do
  case $v in PATH|HOME) ;; *) unset "$v" ;; esac
done

mkdir -p "$DIR"
f="$DIR/.icestore-secret"
if [ -n "${SECRET:-}" ]; then
  (umask 077; printf '%s' "$SECRET" > "$f.tmp" && mv "$f.tmp" "$f")
elif [ ! -s "$f" ]; then
  (umask 077; head -c 40 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$f.tmp" && mv "$f.tmp" "$f")
  log "first start: made SECRET ($f)"
fi
SECRET=$(cat "$f")
export SECRET
export REDIS_URL="${REDIS_URL:-redis://127.0.0.1:6379}"

exec "$@"
