#!/bin/sh
# IceStore start script for Rustrak.
#
#   - SESSION_SECRET_KEY (64 hex characters) made once and kept in
#     /data/icestore/secrets.env, so sign-ins last across restarts.
#   - The first admin: ADMIN_EMAIL (default admin@example.com) with a made
#     password, passed as CREATE_SUPERUSER. Rustrak only uses it while the
#     database has no users, so later changes in the app are kept.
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
ensure_secret SESSION_SECRET_KEY 32
ensure_secret ADMIN_PASSWORD 9
SESSION_SECRET_KEY=${SESSION_SECRET_KEY:-$(secret SESSION_SECRET_KEY)}
ADMIN_PASSWORD=${ADMIN_PASSWORD:-$(secret ADMIN_PASSWORD)}
ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
[ "${#SESSION_SECRET_KEY}" -ge 64 ] || { log "SESSION_SECRET_KEY must be at least 64 characters"; exit 1; }
[ -n "$ADMIN_PASSWORD" ] || { log "could not make ADMIN_PASSWORD"; exit 1; }
export SESSION_SECRET_KEY
export CREATE_SUPERUSER="${CREATE_SUPERUSER:-$ADMIN_EMAIL:$ADMIN_PASSWORD}"

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: key_len=${#SESSION_SECRET_KEY} admin=$ADMIN_EMAIL pass_len=${#ADMIN_PASSWORD}"
  exit 0
fi

mkdir -p /data/ingest /data/plugins /data/sourcemaps

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7238"
cred_add Email "$ADMIN_EMAIL"
cred_add Password "$ADMIN_PASSWORD"
cred_note "This admin is made on the first start only. Change the password in the app."
cred_note "Set PUBLIC_URL to that address so project DSNs point at it."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8080/health" &

exec "$@"
