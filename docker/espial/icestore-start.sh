#!/bin/sh
# IceStore start script for Espial.
#   - CLIENT_SESSION_KEY: made once with Espial's own generatesessionkey and
#     kept in /app/data/secrets.env, so sign-ins survive a new image.
#   - First start: creates the database and the first user (USERNAME,
#     default admin) with a made password, shown in the CREDENTIALS box while
#     /app/data/.admin_password exists.
set -eu

DATA=/app/data
DB=${SQLITE_DATABASE:-$DATA/espial.sqlite3}
PWFILE=$DATA/.admin_password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cd /app

mkdir -p "$DATA"
if ! grep -q '^CLIENT_SESSION_KEY=' "$DATA/secrets.env" 2>/dev/null; then
  (umask 077; ./migration generatesessionkey | grep '^CLIENT_SESSION_KEY=' >> "$DATA/secrets.env")
  log "first start: made the session key"
fi
if [ -z "${CLIENT_SESSION_KEY:-}" ]; then
  CLIENT_SESSION_KEY=$(sed -n 's/^CLIENT_SESSION_KEY=//p' "$DATA/secrets.env")
  export CLIENT_SESSION_KEY
fi

if [ ! -s "$DB" ]; then
  user=${ADMIN_USER:-admin}
  pass=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')
  ./migration createdb --conn "$DB"
  (umask 077; printf '%s\n' "$pass" > "$PWFILE")
  ./migration createuser --conn "$DB" --userName "$user" --userPasswordFile "$PWFILE"
  printf '%s\n' "$user" > "$DATA/.admin_user"
  log "first start: database and user $user made"
fi

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  echo "[icestore] dry run: database, user and session key ready, stopping"
  exit 0
fi

if [ -s "$PWFILE" ]; then
  cred_reset
  cred_add URL "http://<your ZimaOS IP>:7433"
  cred_add USER "$(cat "$DATA/.admin_user" 2>/dev/null || echo admin)"
  cred_add PASSWORD "$(cat "$PWFILE")"
  cred_note "Also saved in /DATA/AppData/espial/data/.admin_password"
  cred_note "Delete that file once you have saved the password."
  /usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/ &
fi

exec "$@"
