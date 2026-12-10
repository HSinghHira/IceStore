#!/bin/sh
# IceStore start script for Gerbera. Upstream's docker-entrypoint.sh runs
# next: it makes config.xml on the first start (then our hook turns the
# web sign-in on) and starts Gerbera as the gerbera user.
#
#   - GERBERA_UI_USER (default admin) and GERBERA_UI_PASSWORD, or a password
#     made and kept in /var/run/gerbera/icestore/secrets.env. Both are only
#     written into config.xml when it is made; later, edit <accounts> there.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/var/run/gerbera/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
ensure_secret UI_PASSWORD 12
PASSWORD_SET=
if [ -n "${GERBERA_UI_PASSWORD:-}" ]; then PASSWORD_SET=1; else GERBERA_UI_PASSWORD=$(secret UI_PASSWORD); fi
GERBERA_UI_USER=${GERBERA_UI_USER:-admin}
[ -n "$GERBERA_UI_PASSWORD" ] || { log "could not make the password"; exit 1; }
export GERBERA_UI_USER GERBERA_UI_PASSWORD

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: user=$GERBERA_UI_USER pass_len=${#GERBERA_UI_PASSWORD} port=${IMAGE_PORT:-}"
  exit 0
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7221"
cred_add USER "$GERBERA_UI_USER"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in GERBERA_UI_PASSWORD)"
else
  cred_add PASSWORD "$GERBERA_UI_PASSWORD"
  cred_note "Also saved in /DATA/AppData/gerbera/config/icestore/secrets.env"
fi
cred_note "TVs and players find Gerbera on their own (DLNA/UPnP)."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${IMAGE_PORT:-7221}/" &

exec /usr/local/bin/docker-entrypoint.sh "$@"
