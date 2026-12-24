#!/bin/sh
# IceStore start script for Portkey.
#
#   /data/config.yml      your links, groups, pages and look (copied from a
#                         starter file on first start; edit it with the
#                         Files app and restart the app)
#   /data/favicon-cache   fetched favicons
#   /data/icons           your own icon files, served at /_/icons/<file>
#
# PORTKEY_* variables from the app settings override config.yml (upstream
# reads them itself). Blank ones are dropped so ZimaOS's empty strings don't
# replace the values in the file.
set -eu
log() { echo "[icestore] $*"; }

mkdir -p /data/favicon-cache /data/icons
if [ ! -s /data/config.yml ]; then
  cp /usr/share/portkey/config.yml /data/config.yml
  log "first start: put a starter config.yml in the data folder. Edit it to add your links."
fi
chown -R nonroot:nonroot /data

for name in $(env | sed -n 's/^\(PORTKEY_[A-Z0-9_]*\)=$/\1/p'); do
  unset "$name"
done

# The container must listen on every address, whatever config.yml says.
export PORTKEY_SERVER_HOST=0.0.0.0
export PORTKEY_SERVER_PORT=3000

cd /opt
exec su-exec nonroot:nonroot /opt/portkey "$@"
