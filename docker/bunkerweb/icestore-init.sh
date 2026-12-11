#!/bin/sh
# IceStore start script for BunkerWeb all-in-one.
#
#   - Every blank variable is dropped, so upstream's default is used.
#   - /data (the ZimaOS bind folder) is given to group nginx (gid 101) with
#     rwx for the group, the way upstream's docs say to prepare a local
#     folder; then upstream's entrypoint runs as nginx.
set -eu

LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: ok"
  exit 0
fi

chown root:nginx /data
chmod 770 /data
chgrp -R nginx /data
chmod -R g+rwX /data

cred_reset
cred_add "Setup wizard" "https://[ZIMAOS-IP-ADDRESS]:7255/setup"
cred_note "Accept the certificate warning, then create the admin account in the wizard."
cred_note "To protect your sites, forward router ports 80 and 443 to 7254 and 7255."
CRED_DELAY=40 /usr/local/lib/icestore/credentials.sh &

exec setpriv --reuid=nginx --regid=nginx --init-groups "$@"
