#!/bin/sh
# IceStore start script for pgAdmin 4 (the image's entrypoint; runs as root):
#
#   - PGADMIN_DEFAULT_EMAIL blank means admin@example.com
#   - PGADMIN_DEFAULT_PASSWORD set in the app settings wins; blank means the
#     one in /var/lib/pgadmin/.icestore-secrets.env, made on first start.
#     pgAdmin only uses it when it makes its database.
#   - the data folder ZimaOS makes is root's; pgAdmin runs as uid 5050, so it
#     is handed to that user before upstream's entrypoint runs
set -eu

DATA=/var/lib/pgadmin
SECRETS=$DATA/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"
if ! grep -q '^ADMIN_PASSWORD=' "$SECRETS"; then
  echo "ADMIN_PASSWORD=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')" >> "$SECRETS"
  log "made an admin password"
fi
umask 022
[ -n "${PGADMIN_DEFAULT_PASSWORD:-}" ] || PGADMIN_DEFAULT_PASSWORD=$(secret ADMIN_PASSWORD)
export PGADMIN_DEFAULT_PASSWORD
export PGADMIN_DEFAULT_EMAIL="${PGADMIN_DEFAULT_EMAIL:-admin@example.com}"
chown -R 5050:0 "$DATA"
# Upstream listens on [::] by default, which fails on hosts without IPv6.
export PGADMIN_LISTEN_ADDRESS="${PGADMIN_LISTEN_ADDRESS:-0.0.0.0}"

cred_reset
cred_add URL "http://<your ZimaOS IP>:7998"
cred_add EMAIL "$PGADMIN_DEFAULT_EMAIL"
cred_add PASSWORD "$PGADMIN_DEFAULT_PASSWORD"
cred_note "This is the password from the first start. If you changed it in pgAdmin, use yours."
cred_note "Also saved in /DATA/AppData/pgadmin/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:80/misc/ping &

# Upstream's entrypoint runs as the pgadmin user (5050).
exec su-exec pgadmin /entrypoint.sh "$@"
