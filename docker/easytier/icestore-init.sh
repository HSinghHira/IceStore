#!/bin/sh
# IceStore start script for EasyTier Web Console. Runs once per start, as root.
#
#   ADMIN_PASSWORD set in the app settings is used only on the first start;
#   blank means one made then and saved in /app/data/.icestore-secrets.env.
#   Change it later in the console. ET_WEB_DB blank means /app/data/et.db;
#   ET_CONFIG_SERVER_PORT blank means 8397.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/app/data/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$(dirname "$SECRETS")"
umask 077
touch "$SECRETS"

# rnd BYTES: random hex. Read from /dev/urandom, so no openssl is needed.
rnd() { head -c "$1" /dev/urandom | od -An -tx1 | tr -d ' \n'; }

# keep NAME BYTES: the value set in the app settings wins; blank means the one
# saved in $SECRETS, made on the first start. Exports NAME.
keep() {
  eval "_v=\${$1:-}"
  if [ -z "$_v" ]; then
    if ! grep -q "^$1=" "$SECRETS"; then
      echo "$1=$(rnd "$2")" >> "$SECRETS"
      log "first start: made $1 (saved in the data folder)"
    fi
    _v=$(secret "$1")
  fi
  eval "$1=\$_v"
  export "$1"
}
umask 022
keep ADMIN_PASSWORD 9
[ -n "${ET_WEB_DB:-}" ] || ET_WEB_DB="/app/data/et.db"
export ET_WEB_DB
[ -n "${ET_CONFIG_SERVER_PORT:-}" ] || ET_CONFIG_SERVER_PORT="8397"
export ET_CONFIG_SERVER_PORT
[ -n "${ET_WEB_FILE_LOG_DIR:-}" ] || ET_WEB_FILE_LOG_DIR="/app/data/logs"
export ET_WEB_FILE_LOG_DIR
mkdir -p /app/data/logs
cd /app/data
# Upstream makes the users admin/admin and user/user in a new database. On
# the first start IceStore lets the console create its database, then gives
# admin a password of its own and user a random one nobody knows.
if ! grep -q '^ICESTORE_LOGIN_DONE=' "$SECRETS"; then
  easytier-web-embed --no-web >/tmp/et-first.log 2>&1 &
  pid=$!
  i=0
  while [ $i -lt 60 ]; do
    if [ -s "$ET_WEB_DB" ] && [ "$(sqlite3 "$ET_WEB_DB" "SELECT count(*) FROM users WHERE username IN ('admin','user')" 2>/dev/null)" = "2" ]; then break; fi
    i=$((i+1)); sleep 1
  done
  kill "$pid" 2>/dev/null || true
  wait "$pid" 2>/dev/null || true
  # The console page sends md5(password); the server keeps argon2 of that.
  ha=$(printf %s "$ADMIN_PASSWORD" | md5sum | cut -d' ' -f1 | tr -d '\n' | argon2 "$(rnd 12)" -i -e)
  hu=$(printf %s "$(rnd 24)" | argon2 "$(rnd 12)" -i -e)
  if sqlite3 "$ET_WEB_DB" "UPDATE users SET password='$ha' WHERE username='admin'; UPDATE users SET password='$hu' WHERE username='user';"; then
    echo "ICESTORE_LOGIN_DONE=1" >> "$SECRETS"
    log "first start: set the admin password (see the CREDENTIALS box)"
  else
    log "could not set the admin password; sign in with admin / admin and change it"
  fi
fi
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add URL "http://<your ZimaOS IP>:8396"
cred_add USERNAME "admin"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_add NODE_CONFIG_SERVER "udp://<your ZimaOS IP>:8397/admin"
cred_note "Also saved in /DATA/AppData/easytier/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:11211/ &

exec "$@"
