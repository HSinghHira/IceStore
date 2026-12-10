#!/bin/sh
# IceStore start script for Databag.
#
#   - ADMIN (the admin password) from the app settings, or one made on the
#     first start and kept in /var/lib/databag/icestore/secrets.env.
#     Upstream's entrypoint writes it into the database on every start.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/var/lib/databag/icestore}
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
ensure_secret ADMIN 12
ADMIN_SET=
if [ -n "${ADMIN:-}" ]; then ADMIN_SET=1; else ADMIN=$(secret ADMIN); fi
[ -n "$ADMIN" ] || { log "could not make the admin password"; exit 1; }
case "$ADMIN" in
  *"'"*) log "ADMIN must not contain a single quote"; exit 1 ;;
esac
export ADMIN

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: admin_len=${#ADMIN}"
  exit 0
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7230/#/admin"
if [ -n "$ADMIN_SET" ]; then
  cred_add ADMIN_PASSWORD "(the one you set in ADMIN)"
else
  cred_add ADMIN_PASSWORD "$ADMIN"
  cred_note "Also saved in /DATA/AppData/databag/data/icestore/secrets.env"
fi
cred_note "Use it on the admin page to make accounts or turn on sign-up."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${DATABAG_PORT:-7000}/" &

exec "$@"
