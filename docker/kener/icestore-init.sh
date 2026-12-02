#!/bin/sh
# IceStore start script for Kener. Runs as root, once per start:
#
#   - KENER_SECRET_KEY: one set in the app settings is used and saved;
#     blank means the saved one, or a new one on first start
#     (/app/database/.icestore-secret).
#   - ORIGIN: Kener refuses form posts from any other address. While it
#     still has [ZIMAOS-IP-ADDRESS], localhost is used and the log says so.
#   - Redis: started here on 127.0.0.1 (no disk), REDIS_URL points at it.
#   - Every blank variable is dropped, so Kener uses its default.
# Then upstream's entrypoint runs Kener as the node user.
set -eu

DIR=/app/database
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  case $v in PATH|HOME) ;; *) unset "$v" ;; esac
done

mkdir -p "$DIR"
f="$DIR/.icestore-secret"
if [ -n "${KENER_SECRET_KEY:-}" ]; then
  (umask 077; printf '%s' "$KENER_SECRET_KEY" > "$f.tmp" && mv "$f.tmp" "$f")
elif [ ! -s "$f" ]; then
  (umask 077; head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$f.tmp" && mv "$f.tmp" "$f")
  log "first start: made KENER_SECRET_KEY ($f)"
fi
KENER_SECRET_KEY=$(cat "$f")
[ -n "$KENER_SECRET_KEY" ] || { log "could not make KENER_SECRET_KEY"; exit 1; }
export KENER_SECRET_KEY

ORIGIN=${ORIGIN:-http://[ZIMAOS-IP-ADDRESS]:7067}
case $ORIGIN in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "ORIGIN is still $ORIGIN: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7067. Until then Kener only accepts sign-in at http://localhost:7067."
    ORIGIN=$(printf '%s' "$ORIGIN" | sed 's/\[ZIMAOS-IP-ADDRESS\]/localhost/') ;;
esac
export ORIGIN

if [ -z "${REDIS_URL:-}" ]; then
  redis-server --bind 127.0.0.1 --port 6379 --save "" --appendonly no --daemonize yes \
    --logfile "" --dir /tmp >/dev/null
  export REDIS_URL=redis://127.0.0.1:6379
  i=0
  until redis-cli -h 127.0.0.1 ping >/dev/null 2>&1; do
    i=$((i + 1)); [ $i -lt 30 ] || { log "Redis did not start"; exit 1; }
    sleep 1
  done
fi

chown -R node:node "$DIR"
# Docker hands stdout/stderr to root; let node write to them.
chown node "/proc/$$/fd/1" "/proc/$$/fd/2"
exec setpriv --reuid=node --regid=node --init-groups ./docker-entrypoint.sh "$@"
