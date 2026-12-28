#!/bin/sh
# IceStore start script for Strapi.
#   - First start (empty /srv/app): copies the project made at build time
#     into the data folder and writes .env with keys and salts made for this
#     install (APP_KEYS, API_TOKEN_SALT, ADMIN_JWT_SECRET, TRANSFER_TOKEN_SALT,
#     JWT_SECRET, ENCRYPTION_KEY), as create-strapi does.
#   - Installs packages again if node_modules is missing.
set -eu
cd /srv/app
if [ ! -f package.json ]; then
  echo "[icestore] first start: copying a new Strapi project into the data folder"
  cp -a /usr/src/app/. /srv/app/
fi
if [ ! -f .env ]; then
  r() { openssl rand -base64 16; }
  umask 077
  cat > .env <<ENV
# Written by IceStore on the first start; the keys are unique to this install.
HOST=0.0.0.0
PORT=1337
APP_KEYS=$(r),$(r),$(r),$(r)
API_TOKEN_SALT=$(r)
ADMIN_JWT_SECRET=$(r)
TRANSFER_TOKEN_SALT=$(r)
JWT_SECRET=$(r)
ENCRYPTION_KEY=$(r)
DATABASE_CLIENT=sqlite
DATABASE_FILENAME=.tmp/data.db
ENV
  umask 022
  echo "[icestore] first start: wrote .env with secrets for this install"
fi
if [ ! -d node_modules ]; then
  echo "[icestore] installing the project's packages"
  npm install --no-audit --no-fund
fi
echo "[icestore] open http://<your ZimaOS IP>:8481/admin and create the first admin account"
exec "$@"
