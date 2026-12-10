#!/bin/sh
# IceStore start script for rustypaste.
#
#   - First start: copies upstream's config.toml to /data/config.toml
#     (listening on 0.0.0.0:8000, files in /data/upload). Edit it with the
#     Files app; rustypaste reloads it by itself.
#   - Uploading needs a token: AUTH_TOKEN from the app settings, or one made
#     and kept in /data/icestore/secrets.env. Reading a paste needs none.
#   - DELETE_TOKEN works the same way for deleting pastes.
#   - Every blank variable is dropped, so the default is used.
set -eu

ROOT=${ICESTORE_ROOT:-/data}
DATA=${ICESTORE_DATA:-$ROOT/icestore}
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
ensure_secret AUTH_TOKEN 24
ensure_secret DELETE_TOKEN 24
TOKEN_SET=
if [ -n "${AUTH_TOKEN:-}" ]; then TOKEN_SET=1; else AUTH_TOKEN=$(secret AUTH_TOKEN); fi
DELETE_TOKEN=${DELETE_TOKEN:-$(secret DELETE_TOKEN)}
[ -n "$AUTH_TOKEN" ] && [ -n "$DELETE_TOKEN" ] || { log "could not make the tokens"; exit 1; }
export AUTH_TOKEN DELETE_TOKEN

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: token_len=${#AUTH_TOKEN} delete_len=${#DELETE_TOKEN}"
  exit 0
fi

mkdir -p "$ROOT/upload"
[ -f "$ROOT/config.toml" ] || cp /usr/share/icestore/config.toml "$ROOT/config.toml"

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7213"
if [ -n "$TOKEN_SET" ]; then
  cred_add TOKEN "(the one you set in AUTH_TOKEN)"
else
  cred_add TOKEN "$AUTH_TOKEN"
  cred_note "Also saved in /DATA/AppData/rustypaste/data/icestore/secrets.env"
fi
cred_note "Upload: curl -F file=@notes.txt -H 'Authorization: <TOKEN>' http://[ZIMAOS-IP-ADDRESS]:7213"
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8000/" &

exec "$@"
