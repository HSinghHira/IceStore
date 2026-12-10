#!/bin/sh
# IceStore start script for Quickshare.
#
#   - DEFAULTADMIN (default admin) and DEFAULTADMINPWD from the app settings,
#     or a password made on the first start. Quickshare only reads them when
#     its database is new.
#   - TOKENSECRET made once, so sign-ins last across restarts.
#   - Kept in /icestore/secrets.env (its own folder, not the shared files).
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/icestore}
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
ensure_secret DEFAULTADMINPWD 12
ensure_secret TOKENSECRET 32
PASSWORD_SET=
if [ -n "${DEFAULTADMINPWD:-}" ]; then PASSWORD_SET=1; else DEFAULTADMINPWD=$(secret DEFAULTADMINPWD); fi
TOKENSECRET=${TOKENSECRET:-$(secret TOKENSECRET)}
DEFAULTADMIN=${DEFAULTADMIN:-admin}
[ -n "$DEFAULTADMINPWD" ] && [ -n "$TOKENSECRET" ] || { log "could not make the secrets"; exit 1; }
export DEFAULTADMIN DEFAULTADMINPWD TOKENSECRET

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: user=$DEFAULTADMIN pass_len=${#DEFAULTADMINPWD} token_len=${#TOKENSECRET}"
  exit 0
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7233"
cred_add USER "$DEFAULTADMIN"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in DEFAULTADMINPWD)"
else
  cred_add PASSWORD "$DEFAULTADMINPWD"
  cred_note "Also saved in /DATA/AppData/quickshare/config/secrets.env"
fi
cred_note "Set on the first start only; change it later in Settings."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8686/" &

exec "$@"
