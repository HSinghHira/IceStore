#!/bin/sh
# IceStore start script for Docusaurus. Runs once per start:
#   - first start (empty /site): copies the starter site, with its
#     node_modules, from the image into the data folder.
#   - a site without node_modules (one you copied in yourself): npm install.
# Then the Docusaurus server, which rebuilds the page when files change.
set -eu
cd /site
if [ -z "$(ls -A /site 2>/dev/null)" ]; then
  echo "[icestore] first start: copying the starter site into the data folder"
  cp -a /usr/src/site/. /site/
fi
if [ -f package.json ] && [ ! -d node_modules ]; then
  echo "[icestore] installing the site's packages"
  npm install --no-audit --no-fund
fi
exec "$@"
