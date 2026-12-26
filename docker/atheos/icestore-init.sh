#!/bin/bash
# IceStore start script for Atheos. Runs as root, once per start:
#
#   - /data/html: the whole app. The release is copied in on first start;
#     after that Atheos keeps its users, settings, plugins, themes and
#     your projects (workspace/) there and updates itself in place.
#   - Apache runs as www-data, which owns /data/html.
#
# Atheos's own install page makes the first user on the first visit.
set -euo pipefail

WEB=/data/html
log() { echo "[icestore] $*"; }

if [ ! -f "$WEB/index.php" ]; then
  log "first start: copying Atheos into $WEB"
  mkdir -p "$WEB"
  cp -a /opt/atheos/. "$WEB/"
  touch "$WEB/config.php"
fi
if [ ! -L /var/www/html ]; then
  rm -rf /var/www/html
  ln -s "$WEB" /var/www/html
fi
chown -R www-data:www-data "$WEB"
git config --system --add safe.directory '*'

if [ ! -f "$WEB/data/users.json" ]; then
  log "Atheos is not set up yet: open it right away and make the first user. Until then anyone who can open the page can."
fi
exec "$@"
