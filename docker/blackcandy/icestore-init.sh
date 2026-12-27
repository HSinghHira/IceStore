#!/bin/sh
# IceStore start script for Black Candy. Runs as root, once per start:
#
#   - SECRET_KEY_BASE: set in the app settings wins; blank means the one in
#     /rails/storage/.icestore-secret-key-base, made on first start.
#   - first start: the database is made (upstream's seed adds the admin
#     admin@admin.com with the password foobar), then the admin gets the
#     password in /rails/storage/.icestore-password instead.
#   - Blank variables are dropped, so the app uses its defaults
#     (ZimaOS passes settings left empty as empty strings).
#
# Then upstream's entrypoint runs, unchanged (it drops to the app user).
set -eu

DATA=/rails/storage
KEY_FILE=$DATA/.icestore-secret-key-base
PASS_FILE=$DATA/.icestore-password
DONE_FILE=$DATA/.icestore-admin-password-set
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
chown app:app "$DATA"

umask 077
if [ ! -s "$KEY_FILE" ]; then
  head -c 64 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$KEY_FILE.tmp"
  mv "$KEY_FILE.tmp" "$KEY_FILE"
fi
if [ ! -s "$PASS_FILE" ]; then
  head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
fi
chown app:app "$KEY_FILE" "$PASS_FILE"
umask 022

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done
[ -n "${SECRET_KEY_BASE:-}" ] || SECRET_KEY_BASE=$(cat "$KEY_FILE")
export SECRET_KEY_BASE

cd /rails
if [ ! -f "$DONE_FILE" ]; then
  log "first start: making the database and the admin's password."
  gosu app ./bin/rails db:prepare
  BC_ADMIN_PASSWORD=$(cat "$PASS_FILE") gosu app ./bin/rails runner \
    'u = User.find_by(email: "admin@admin.com"); u.update!(password: ENV.fetch("BC_ADMIN_PASSWORD")) if u'
  touch "$DONE_FILE"
  chown app:app "$DONE_FILE"
fi

cred_reset
cred_add URL "http://<your ZimaOS IP>:7589"
cred_add EMAIL "admin@admin.com"
cred_add PASSWORD "$(cat "$PASS_FILE")"
cred_note "Also saved in /DATA/AppData/blackcandy/storage/.icestore-password"
cred_note "Change the email and password in Settings, Account. After that, this box is out of date."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:80/ &

exec "$@"
