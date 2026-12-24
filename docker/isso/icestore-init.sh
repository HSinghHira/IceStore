#!/bin/sh
# IceStore start script for Isso. Runs once per start:
#
#   1. isso-config.py writes /config/isso.cfg from the app settings
#      (ISSO_HOST, ISSO_MODERATION, ISSO_SMTP_* ...; the full table is in
#      isso-config.py) and makes the admin password and hash salt on the
#      first start (/config/.icestore-secrets).
#   2. The CREDENTIALS box with the admin page and password.
#   3. exec upstream's gunicorn command.
set -eu

CONFIG_DIR=${ISSO_CONFIG_DIR:-/config}
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$CONFIG_DIR" /db
/isso/bin/python /usr/local/lib/icestore/isso-config.py "$CONFIG_DIR"

ADMIN_PASSWORD=$(sed -n 's/^ADMIN_PASSWORD=//p' "$CONFIG_DIR/.icestore-secrets")
[ -n "${ISSO_ADMIN_PASSWORD:-}" ] && ADMIN_PASSWORD=$ISSO_ADMIN_PASSWORD

cred_reset
cred_add "ADMIN PAGE" "http://<your ZimaOS IP>:7653/admin/"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "Add the embed code to your site: <script data-isso=\"http://<your ZimaOS IP>:7653/\" src=\"http://<your ZimaOS IP>:7653/js/embed.min.js\"></script>"
case "${ISSO_HOST:-}" in
  ""|CHANGEME) cred_note "Set ISSO_HOST in the app settings to your site's address, or browsers will refuse the comments." ;;
esac
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/info &

exec "$@"
