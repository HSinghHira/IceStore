#!/bin/sh
# IceStore start script for Algernon.
#
#   - /srv/algernon is the folder Algernon serves (Markdown, HTML, Lua,
#     Pongo2, Amber, JSX ...). When it is empty on first start, a small
#     welcome page is put there so the app shows something.
#   - /var/lib/algernon keeps Algernon's own database (users and
#     permissions, Lua key/value data) outside the served folder.
#   - ALGERNON_MODE picks how files are served: "dev" (default; shows Lua
#     errors in the browser, no caching, so a saved file shows at once) or
#     "prod" (caching on, no error pages). --autorefresh is left out: its
#     event stream points browsers at localhost:3000, which is wrong behind
#     the published port.
#   - ALGERNON_ARGS adds any other algernon command line flags.
set -eu
log() { echo "[icestore] $*"; }

SRV=/srv/algernon
DB_DIR=/var/lib/algernon
mkdir -p "$SRV" "$DB_DIR"

if [ -z "$(ls -A "$SRV" 2>/dev/null)" ]; then
  cp -a /usr/share/algernon/welcome/. "$SRV/"
  log "first start: put a welcome page in the served folder. Replace it with your own files."
fi

set -- --httponly --noninteractive --nobanner \
  --boltdb "$DB_DIR/algernon.db" \
  --addr :3000

case "${ALGERNON_MODE:-dev}" in
  prod) set -- "$@" --cachesize 67108864 ;;
  *)    set -- "$@" --debug --nocache ;;
esac

# Extra flags from the app settings, split on spaces on purpose.
# shellcheck disable=SC2086
[ -z "${ALGERNON_ARGS:-}" ] || set -- "$@" $ALGERNON_ARGS

log "serving $SRV on port 3000 (mode ${ALGERNON_MODE:-dev})"
exec /usr/local/bin/algernon "$@" "$SRV"
