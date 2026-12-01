#!/bin/sh
# IceStore start script for Scrabble. ZimaOS makes the data folder as root,
# and the app runs as the unprivileged user "app" (uid 10001, as upstream),
# so give that folder to the app user, then start the app as that user.
set -eu

DATA=${SCRABBLE_DATA_DIR:-/data}

# ZimaOS passes settings left empty as empty strings; drop them so the
# app's defaults apply.
for v in SCRABBLE_PUBLIC_URL ARCADE_URL ARCADE_PUBLIC_URL ARCADE_KEY; do
  eval "_v=\${$v:-}"
  [ -n "$_v" ] || unset "$v"
done

if [ "$(id -u)" = "0" ]; then
  mkdir -p "$DATA"
  chown -R app:app "$DATA"
  exec su-exec app "$@"
fi
exec "$@"
