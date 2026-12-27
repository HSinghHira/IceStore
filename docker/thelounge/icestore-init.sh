#!/bin/sh
# IceStore start script for The Lounge. Runs as root, once per start:
#
#   - gives /var/opt/thelounge (the ZimaOS data folder) to the node user;
#   - when there are no users yet, makes THELOUNGE_ADMIN_USER (default admin)
#     with THELOUNGE_ADMIN_PASSWORD, or with a password made now and kept in
#     /var/opt/thelounge/.icestore-admin-password;
#   - prints the login in a CREDENTIALS box;
#
# then runs upstream's thelounge command as the node user.
set -eu

HOME_DIR=${THELOUNGE_HOME:-/var/opt/thelounge}
PASS_FILE=$HOME_DIR/.icestore-admin-password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

as_node() { su-exec node:node "$@"; }

mkdir -p "$HOME_DIR/users"
chown -R node:node "$HOME_DIR"

USER_NAME=${THELOUNGE_ADMIN_USER:-}
[ -n "$USER_NAME" ] || USER_NAME=admin
if [ -z "$(ls -A "$HOME_DIR/users" 2>/dev/null)" ]; then
  if [ -n "${THELOUNGE_ADMIN_PASSWORD:-}" ]; then
    PASSWORD=$THELOUNGE_ADMIN_PASSWORD
  else
    umask 077
    head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$PASS_FILE.tmp"
    mv "$PASS_FILE.tmp" "$PASS_FILE"
    chown node:node "$PASS_FILE"
    umask 022
    PASSWORD=$(cat "$PASS_FILE")
  fi
  as_node env THELOUNGE_HOME="$HOME_DIR" thelounge add "$USER_NAME" --password "$PASSWORD" --save-logs
  log "first start: made the user $USER_NAME."
fi

cred_reset
cred_add URL "http://<your ZimaOS IP>:7542"
if [ -s "$PASS_FILE" ]; then
  cred_add USER "$USER_NAME"
  cred_add PASSWORD "$(cat "$PASS_FILE")"
  cred_note "The first user's password. If you changed it in Settings, use yours."
else
  cred_note "Sign in with the users in /DATA/AppData/thelounge/data/users."
fi
cred_note "Add more users with: thelounge add <name> (in the app's terminal)."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:9000/ &

unset THELOUNGE_ADMIN_PASSWORD THELOUNGE_ADMIN_USER
exec su-exec node:node env HOME=/home/node thelounge "$@"
