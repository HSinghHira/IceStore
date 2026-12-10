#!/bin/sh
# IceStore start script for Traggo.
#
#   - Traggo makes its first user from TRAGGO_DEFAULT_USER_NAME and
#     TRAGGO_DEFAULT_USER_PASS when the database has no users; upstream's
#     default is admin/admin. Unless the password is set in the app
#     settings, it is the one in data/icestore/secrets.env, made on the
#     first start. Changing it later does nothing: change it in Traggo.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/opt/traggo/data/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
ensure_secret ADMIN_PASSWORD 12
PASSWORD_SET=
if [ -n "${TRAGGO_DEFAULT_USER_PASS:-}" ]; then PASSWORD_SET=1; else TRAGGO_DEFAULT_USER_PASS=$(secret ADMIN_PASSWORD); fi
[ -n "$TRAGGO_DEFAULT_USER_PASS" ] || { log "could not make the admin password"; exit 1; }
TRAGGO_DEFAULT_USER_NAME=${TRAGGO_DEFAULT_USER_NAME:-admin}
TRAGGO_DATABASE_CONNECTION=${TRAGGO_DATABASE_CONNECTION:-data/traggo.db}
export TRAGGO_DEFAULT_USER_NAME TRAGGO_DEFAULT_USER_PASS TRAGGO_DATABASE_CONNECTION

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: user=$TRAGGO_DEFAULT_USER_NAME pass_len=${#TRAGGO_DEFAULT_USER_PASS}"
  exit 0
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7199"
cred_add USER "$TRAGGO_DEFAULT_USER_NAME"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in TRAGGO_DEFAULT_USER_PASS)"
else
  cred_add PASSWORD "$TRAGGO_DEFAULT_USER_PASS"
  cred_note "Also saved in /DATA/AppData/traggo/data/icestore/secrets.env"
fi
cred_note "This is the first account, made on the first start. Change the password in Traggo under Settings."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${TRAGGO_PORT:-3030}/" &

exec "$@"
