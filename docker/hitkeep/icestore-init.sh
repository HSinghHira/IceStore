#!/bin/sh
# IceStore start script for HitKeep.
#
#   - HITKEEP_JWT_SECRET made once and kept in
#     /var/lib/hitkeep/data/icestore/secrets.env, so sign-ins last.
#   - Makes the archive and backup folders inside the data folder.
#   - Every blank variable is dropped, so the default is used.
#   - The first account is made in the browser.
set -eu

DATA=${ICESTORE_DATA:-/var/lib/hitkeep/data/icestore}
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
ensure_secret HITKEEP_JWT_SECRET 32
HITKEEP_JWT_SECRET=${HITKEEP_JWT_SECRET:-$(secret HITKEEP_JWT_SECRET)}
[ -n "$HITKEEP_JWT_SECRET" ] || { log "could not make HITKEEP_JWT_SECRET"; exit 1; }
export HITKEEP_JWT_SECRET

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: secret_len=${#HITKEEP_JWT_SECRET}"
  exit 0
fi

mkdir -p "${HITKEEP_ARCHIVE_PATH:-/var/lib/hitkeep/data/archive}" "${HITKEEP_BACKUP_PATH:-/var/lib/hitkeep/data/backups}"

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7235"
cred_note "Open that address and make the first account; it becomes the owner."
cred_note "Set HITKEEP_PUBLIC_URL to that address so tracking snippets use it."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8080/" &

exec "$@"
