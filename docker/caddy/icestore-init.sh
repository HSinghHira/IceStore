#!/bin/sh
# IceStore start script for Caddy. On first start (an empty /etc/caddy or
# /srv), writes a starter Caddyfile and Caddy's welcome page. Then runs the
# command given (upstream's `caddy run ...`).
set -eu
CONF=${ICESTORE_CONF:-/etc/caddy}
SITE=${ICESTORE_SITE:-/srv}
SHARE=${ICESTORE_SHARE:-/usr/share/caddy}

mkdir -p "$CONF" "$SITE"
if [ ! -e "$CONF/Caddyfile" ]; then
  cp "$SHARE/Caddyfile.starter" "$CONF/Caddyfile"
  echo "[icestore] first start: wrote a starter Caddyfile in AppData/caddy/config. Edit it, then restart the app."
fi
if [ -z "$(ls -A "$SITE" 2>/dev/null)" ]; then
  cp "$SHARE/index.html" "$SITE/index.html"
  echo "[icestore] the site folder was empty: added Caddy's welcome page (AppData/caddy/site/index.html)."
fi

exec "$@"
