#!/bin/sh
# IceStore start script for Wiki|Docs. Runs as root, then becomes node
# (uid 1000), the user upstream's image runs as.
#
#   - SECRET: upstream's image has an insecure default. Unless SECRET or
#     SECRET_FILE is set in the app settings, one is made on the first start
#     and kept in /var/lib/wikidocs/icestore/secrets.env. Keep it: changing
#     it signs everyone out and breaks every stored password.
#   - The datasets folder is given to node (ZimaOS makes it as root).
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/var/lib/wikidocs/icestore}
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
ensure_secret SECRET 32
if [ -z "${SECRET_FILE:-}" ] && { [ -z "${SECRET:-}" ] || [ "$SECRET" = wikidocs-insecure-secret-to-be-changed ]; }; then
  SECRET=$(secret SECRET)
fi
[ -n "${SECRET_FILE:-}" ] || [ -n "${SECRET:-}" ] || { log "could not make the secret"; exit 1; }
export SECRET

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: secret_len=${#SECRET} mode=${MODE:-public}"
  exit 0
fi

D=${DATASETS:-/var/lib/wikidocs/datasets}
mkdir -p "$D"
[ "$(stat -c %u "$D")" = 1000 ] || chown -R 1000:1000 "$D"

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7215"
cred_note "Open the address and follow the setup page to make the administrator account."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${PORT:-3210}/" &

exec setpriv --reuid=1000 --regid=1000 --init-groups "$@"
