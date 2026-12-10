#!/bin/sh
# IceStore start script for Will Be Done.
#
#   - WBD_CALENDAR_ENCRYPTION_KEY made once and kept in
#     /var/lib/will-be-done/icestore/secrets.env. It encrypts saved calendar
#     links; without it calendar sync is off.
#   - Every blank variable is dropped, so the default is used.
#   - Accounts are made on the sign-up page.
set -eu

DATA=${ICESTORE_DATA:-/var/lib/will-be-done/icestore}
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
ensure_secret WBD_CALENDAR_ENCRYPTION_KEY 32
WBD_CALENDAR_ENCRYPTION_KEY=${WBD_CALENDAR_ENCRYPTION_KEY:-$(secret WBD_CALENDAR_ENCRYPTION_KEY)}
[ "${#WBD_CALENDAR_ENCRYPTION_KEY}" -ge 32 ] || { log "WBD_CALENDAR_ENCRYPTION_KEY must be at least 32 characters"; exit 1; }
export WBD_CALENDAR_ENCRYPTION_KEY

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: key_len=${#WBD_CALENDAR_ENCRYPTION_KEY}"
  exit 0
fi

mkdir -p "${WBD_DB_PATH:-/var/lib/will-be-done/db}"

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7237"
cred_note "Open that address and sign up; the account is made on the spot."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:3000/" &

exec "$@"
