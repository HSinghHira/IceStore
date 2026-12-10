#!/bin/sh
# IceStore start script for Dozzle.
#
#   - DOZZLE_AUTH_PROVIDER is simple unless set in the app settings.
#   - With simple sign-in and no /data/users.yml yet, it is made with
#     `dozzle generate`: user DOZZLE_ADMIN_USER (default admin) with
#     DOZZLE_ADMIN_PASSWORD or a password made and kept in
#     /data/icestore/secrets.env. Add more users by editing users.yml.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/data/icestore}
USERS=${DOZZLE_USERS_FILE:-/data/users.yml}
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
user=${DOZZLE_ADMIN_USER:-admin}
PASSWORD_SET=
if [ -n "${DOZZLE_ADMIN_PASSWORD:-}" ]; then PASSWORD_SET=1; pass=$DOZZLE_ADMIN_PASSWORD; else pass=$(secret ADMIN_PASSWORD); fi
unset DOZZLE_ADMIN_PASSWORD DOZZLE_ADMIN_USER
[ -n "$pass" ] || { log "could not make the password"; exit 1; }
export DOZZLE_AUTH_PROVIDER=${DOZZLE_AUTH_PROVIDER:-simple}

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: auth=$DOZZLE_AUTH_PROVIDER user=$user pass_len=${#pass}"
  exit 0
fi

if [ "$DOZZLE_AUTH_PROVIDER" = simple ] && [ ! -f "$USERS" ] && [ ! -f /data/users.yaml ]; then
  /dozzle generate "$user" --password "$pass" --name "$user" > "$USERS.tmp"
  mv "$USERS.tmp" "$USERS"
  chmod 600 "$USERS"
  log "made $USERS with the user $user"
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7220"
cred_add USER "$user"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in DOZZLE_ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$pass"
  cred_note "Also saved in /DATA/AppData/dozzle/data/icestore/secrets.env"
fi
cred_note "Users live in /DATA/AppData/dozzle/data/users.yml."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8080/healthcheck" &

exec "$@"
