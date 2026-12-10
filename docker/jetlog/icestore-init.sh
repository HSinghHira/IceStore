#!/bin/sh
# IceStore start script for Jetlog. Upstream's /entrypoint.sh then chowns
# /data to PUID:PGID and starts the server as that user.
#
#   - SECRET_KEY is made on the first start and kept in
#     /data/icestore/secrets.env, unless it is set in the app settings.
#   - The first user (admin) gets JETLOG_ADMIN_PASSWORD, or a password made
#     for this install. It is only used when the database is made, on the
#     very first start; change it later in Jetlog's settings.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/data/icestore}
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
ensure_secret SECRET_KEY 32
ensure_secret ADMIN_PASSWORD 12
SECRET_KEY=${SECRET_KEY:-$(secret SECRET_KEY)}
PASSWORD_SET=
if [ -n "${JETLOG_ADMIN_PASSWORD:-}" ]; then PASSWORD_SET=1; else JETLOG_ADMIN_PASSWORD=$(secret ADMIN_PASSWORD); fi
[ -n "$SECRET_KEY" ] && [ -n "$JETLOG_ADMIN_PASSWORD" ] || { log "could not make the secrets"; exit 1; }
export SECRET_KEY JETLOG_ADMIN_PASSWORD

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: key_len=${#SECRET_KEY} pass_len=${#JETLOG_ADMIN_PASSWORD}"
  exit 0
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7214"
cred_add USER admin
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in JETLOG_ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$JETLOG_ADMIN_PASSWORD"
  cred_note "Also saved in /DATA/AppData/jetlog/data/icestore/secrets.env"
fi
cred_note "Set on the very first start. Change it later in Jetlog's settings."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${JETLOG_PORT:-3000}/" &

exec "$@"
