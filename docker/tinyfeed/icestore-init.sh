#!/bin/sh
# IceStore start script for tinyfeed. Runs once per start:
#
#   - /data/feeds.txt: the feed list, one URL per line. First start writes a
#     few example feeds; edit the file and restart the app (or wait for the
#     next refresh) to change them.
#   - tinyfeed runs in daemon mode and rewrites /data/www/index.html every
#     TINYFEED_INTERVAL minutes (default 60). It is started again if it stops.
#   - nginx serves that page on port 80.
set -eu

FEEDS=/data/feeds.txt
OUT=/data/www/index.html
mkdir -p /data/www

if [ ! -f "$FEEDS" ]; then
  cat > "$FEEDS" <<'LIST'
https://github.blog/feed/
https://hnrss.org/frontpage
https://www.theverge.com/rss/index.xml
https://feeds.arstechnica.com/arstechnica/index
LIST
  echo "[icestore] first start: wrote example feeds to $FEEDS. Edit it to pick your own."
fi
if [ ! -s "$OUT" ]; then
  printf '%s\n' '<!doctype html><meta charset="utf-8"><meta http-equiv="refresh" content="10"><title>tinyfeed</title><p style="font-family:sans-serif">Fetching your feeds, this page reloads in a few seconds.</p>' > "$OUT"
fi

set -- --daemon -i "$FEEDS" -o "$OUT" -I "${TINYFEED_INTERVAL:-60}" \
  -n "${TINYFEED_NAME:-Feed}"
[ -z "${TINYFEED_DESCRIPTION:-}" ] || set -- "$@" -d "$TINYFEED_DESCRIPTION"
[ -z "${TINYFEED_LIMIT:-}" ] || set -- "$@" -l "$TINYFEED_LIMIT"
[ -z "${TINYFEED_LIMIT_PER_FEED:-}" ] || set -- "$@" -L "$TINYFEED_LIMIT_PER_FEED"
[ -z "${TINYFEED_ORDER_BY:-}" ] || set -- "$@" -O "$TINYFEED_ORDER_BY"
[ -z "${TINYFEED_STYLESHEET:-}" ] || set -- "$@" -s "$TINYFEED_STYLESHEET"

(
  while :; do
    /usr/local/bin/tinyfeed "$@" || echo "[icestore] tinyfeed stopped (exit $?); starting it again in 30 seconds"
    sleep 30
  done
) &

exec nginx -g 'daemon off;'
