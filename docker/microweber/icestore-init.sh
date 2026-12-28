#!/bin/sh
# IceStore start script for Microweber. Runs as root, once per start:
#   - first start (empty /var/www/html): copies the site code from the image
#     into the data folder. The web installer then writes the config and the
#     app key there, so every install has its own.
#   - makes the folder writable by Apache (www-data).
# Then upstream's entrypoint and Apache.
set -eu
SITE=/var/www/html
if [ -z "$(ls -A "$SITE" 2>/dev/null)" ]; then
  echo "[icestore] first start: copying Microweber into the data folder"
  cp -a /usr/src/microweber/. "$SITE/"
fi
chown -R www-data:www-data "$SITE"
exec docker-php-entrypoint "$@"
