#!/bin/sh
# Typemill start script for IceStore. Like upstream's init-server: each data
# folder (content, themes, media, settings, plugins, data) that is still empty
# gets Typemill's defaults, cache is made, everything is given to www-data
# (Apache's user), and Apache starts. Nothing is copied over files you have.
set -eu
cd /var/www/html
for d in content themes media settings plugins data; do
  mkdir -p "$d"
  if [ -z "$(ls -A "$d" 2>/dev/null)" ]; then
    echo "icestore: filling $d with Typemill's defaults"
    cp -a "/opt/typemill-defaults/$d/." "$d/"
  fi
done
mkdir -p cache
chown -R www-data:www-data content themes media settings plugins data cache
exec docker-php-entrypoint "$@"
