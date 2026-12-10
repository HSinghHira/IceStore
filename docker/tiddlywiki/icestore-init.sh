#!/bin/sh
# IceStore start script for TiddlyWiki. Runs as root, then becomes node
# (uid 1000), the user upstream's image runs as.
#
#   - TW_USERNAME (default admin) and TW_PASSWORD from the app settings, or
#     a password made on the first start and kept in
#     /var/lib/tiddlywiki/.icestore/secrets.env. The browser asks for them.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/var/lib/tiddlywiki/.icestore}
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
PASSWORD_SET=
if [ -n "${TW_PASSWORD:-}" ]; then PASSWORD_SET=1; else TW_PASSWORD=$(secret PASSWORD); fi
if [ -z "${TW_USERNAME:-}" ] || [ "$TW_USERNAME" = anonymous ]; then TW_USERNAME=admin; fi
[ -n "$TW_PASSWORD" ] || { log "could not make the password"; exit 1; }
export TW_USERNAME TW_PASSWORD

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: user=$TW_USERNAME pass_len=${#TW_PASSWORD}"
  exit 0
fi

[ "$(stat -c %u /var/lib/tiddlywiki)" = 1000 ] || chown -R 1000:1000 /var/lib/tiddlywiki

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7225"
cred_add USER "$TW_USERNAME"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in TW_PASSWORD)"
else
  cred_add PASSWORD "$TW_PASSWORD"
  cred_note "Also saved in /DATA/AppData/tiddlywiki/data/.icestore/secrets.env"
fi
/usr/local/lib/icestore/credentials.sh "http://${TW_USERNAME}:${TW_PASSWORD}@127.0.0.1:${TW_PORT:-8080}/status" &

exec setpriv --reuid=1000 --regid=1000 --init-groups "$@"
