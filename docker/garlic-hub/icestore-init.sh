#!/bin/bash
# IceStore start script for Garlic-Hub. Upstream's entrypoint already makes
# every secret this install needs (APP_SECRET and the RSA and encryption keys,
# kept in /var/www/var/keys) and runs the migrations, so this only makes sure
# the two data folders exist, then hands over to it. On the first visit the
# app asks you to create the admin account.
set -eu
mkdir -p /var/www/var /var/www/public/var
exec /usr/local/bin/entrypoint.sh "$@"
