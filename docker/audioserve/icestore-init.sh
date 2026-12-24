#!/bin/sh
# IceStore start script for audioserve (runs as root).
#
#   /data/secrets.env        SHARED_SECRET, made on the first start
#   /data/audioserve.secret  audioserve's own token key (it makes it)
#   /data/...                positions database, tag and icon caches
#
# AUDIOSERVE_SHARED_SECRET from the app settings wins over the saved one.
# Every other AUDIOSERVE_* setting is read by audioserve itself; blank ones
# are dropped so they mean "use the default".
set -eu

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

DATA=${ICESTORE_DATA:-/data}
SECRETS=$DATA/secrets.env
mkdir -p "$DATA"
umask 077
touch "$SECRETS"
ensure_secret SHARED_SECRET 12
umask 022
[ -n "$(secret SHARED_SECRET)" ] || { log "could not make the shared secret"; exit 1; }

for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do unset "$v"; done
if [ -n "${AUDIOSERVE_SHARED_SECRET:-}" ]; then
  log "using AUDIOSERVE_SHARED_SECRET from the app settings"
else
  AUDIOSERVE_SHARED_SECRET=$(secret SHARED_SECRET)
fi
export AUDIOSERVE_SHARED_SECRET

chown -R 1000:1000 "$DATA"

cred_reset
cred_add "URL" "http://<your ZimaOS IP>:7615"
cred_add "SHARED SECRET" "$AUDIOSERVE_SHARED_SECRET"
cred_note "Type the shared secret in the player to sign in. Put audiobooks (one folder per book) in /DATA/Media/Audiobooks."

[ -z "${ICESTORE_DRY_RUN:-}" ] || { log "dry run: done"; exit 0; }
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/ &

cd /audioserve
exec su-exec 1000:1000 ./audioserve "$@"
