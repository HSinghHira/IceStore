#!/bin/bash
# IceStore start script for Cypht. Runs as root, then hands over to
# upstream's docker-entrypoint.sh (database tables, the first account, the
# site config, then nginx and php-fpm).
#
#   - Blank settings are dropped: ZimaOS passes a setting left empty as an
#     empty string, which would hide Cypht's default from its .env file.
#   - Accounts, settings and sessions live in SQLite at
#     /var/lib/hm3/cypht.db (the data folder) unless DB_* settings say
#     otherwise.
#   - AUTH_PASSWORD: blank means the one in /var/lib/hm3/.admin_password,
#     made on first start. Cypht makes the account only when it does not
#     exist yet; later changes are made in Cypht.
set -euo pipefail

DATA=${ICESTORE_DATA:-/var/lib/hm3}
PASS_FILE=$DATA/.admin_password
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$DATA"

# ---- first account ----
[ -n "${AUTH_USERNAME:-}" ] || AUTH_USERNAME=admin
PASSWORD_SET=
if [ -n "${AUTH_PASSWORD:-}" ]; then
  PASSWORD_SET=1
elif [ -s "$PASS_FILE" ]; then
  AUTH_PASSWORD=$(cat "$PASS_FILE")
else
  (umask 077; openssl rand -hex 12 > "$PASS_FILE.tmp")
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  AUTH_PASSWORD=$(cat "$PASS_FILE")
  log "first start: made the $AUTH_USERNAME password in $PASS_FILE."
fi
[ -n "$AUTH_PASSWORD" ] || { log "could not make the password (is openssl missing?)"; exit 1; }
export AUTH_USERNAME AUTH_PASSWORD
[ -n "${ADMIN_USERS:-}" ] || export ADMIN_USERS=$AUTH_USERNAME

# ---- one container: SQLite and DB sessions, settings and accounts ----
: "${DB_DRIVER:=sqlite}"
if [ "$DB_DRIVER" = sqlite ]; then
  : "${DB_NAME:=$DATA/cypht.db}"
fi
: "${AUTH_TYPE:=DB}" "${USER_CONFIG_TYPE:=DB}" "${SESSION_TYPE:=DB}"
export DB_DRIVER DB_NAME AUTH_TYPE USER_CONFIG_TYPE SESSION_TYPE
export ATTACHMENT_DIR="${ATTACHMENT_DIR:-$DATA/attachments}"
export USER_SETTINGS_DIR="${USER_SETTINGS_DIR:-$DATA/users}"

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: DB=$DB_DRIVER:$DB_NAME user=$AUTH_USERNAME admins=$ADMIN_USERS"
  exit 0
fi

mkdir -p "$ATTACHMENT_DIR"
# Upstream's setup runs as root: make the SQLite file first, so it belongs
# to www-data (php-fpm) and not to root.
if [ "$DB_DRIVER" = sqlite ] && [ ! -e "$DB_NAME" ]; then
  : > "$DB_NAME"
fi
chown -R www-data:www-data "$DATA"

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7180"
cred_add USERNAME "$AUTH_USERNAME"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in AUTH_PASSWORD)"
else
  cred_add PASSWORD "$AUTH_PASSWORD"
  cred_note "Also saved in /DATA/AppData/cypht/data/.admin_password"
fi
cred_note "Then add your mail accounts under Settings > Servers."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1/ &

exec /usr/local/bin/docker-entrypoint.sh "$@"
