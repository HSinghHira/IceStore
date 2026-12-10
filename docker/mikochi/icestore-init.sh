#!/bin/sh
# IceStore start script for Mikochi.
#
#   - USERNAME (default admin) and PASSWORD from the app settings, or a
#     password made on the first start; JWT_SECRET made once so sign-ins
#     last across restarts. Kept in /config/icestore/secrets.env.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/config/icestore}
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
ensure_secret PASSWORD 12
ensure_secret JWT_SECRET 32
PASSWORD_SET=
if [ -n "${PASSWORD:-}" ]; then PASSWORD_SET=1; else PASSWORD=$(secret PASSWORD); fi
JWT_SECRET=${JWT_SECRET:-$(secret JWT_SECRET)}
USERNAME=${USERNAME:-admin}
[ -n "$PASSWORD" ] && [ -n "$JWT_SECRET" ] || { log "could not make the secrets"; exit 1; }
export USERNAME PASSWORD JWT_SECRET

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: user=$USERNAME pass_len=${#PASSWORD} jwt_len=${#JWT_SECRET}"
  exit 0
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7224"
cred_add USER "$USERNAME"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in PASSWORD)"
else
  cred_add PASSWORD "$PASSWORD"
  cred_note "Also saved in /DATA/AppData/mikochi/config/icestore/secrets.env"
fi
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8080/" &

exec "$@"
