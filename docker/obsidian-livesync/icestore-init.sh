#!/bin/sh
# IceStore start script for CouchDB as a Self-hosted LiveSync server. Runs as
# root, once per start:
#
#   - first start: /opt/couchdb/etc/local.d/10-livesync.ini with the settings
#     upstream's couchdb-init.sh sets (single node, require_valid_user, CORS
#     for app://obsidian.md, capacitor://localhost and http://localhost,
#     large request and document sizes). It is yours to edit afterwards; it is
#     never overwritten. Delete it to get the default back.
#   - the admin account COUCHDB_USER (default "admin"), with COUCHDB_PASSWORD
#     or, when that is blank, a password made on the first start and kept in
#     /opt/couchdb/data/icestore-secrets.env. The cookie secret is made too.
#
# Then upstream's entrypoint fixes owners and starts CouchDB.
set -eu

DATA=/opt/couchdb/data
CONF=/opt/couchdb/etc/local.d
SECRETS=$DATA/icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA" "$CONF"
(umask 077; touch "$SECRETS")

if [ ! -s "$CONF/10-livesync.ini" ]; then
  log "first start: writing $CONF/10-livesync.ini"
  cat > "$CONF/10-livesync.ini" <<'INIEOF'
; Written by IceStore on the first start for Self-hosted LiveSync. Edit it as
; you like; it is never overwritten. Delete it to get this default back.
[couchdb]
single_node = true
max_document_size = 50000000

[chttpd]
bind_address = 0.0.0.0
require_valid_user = true
max_http_request_size = 4294967296
enable_cors = true

[chttpd_auth]
require_valid_user = true

[httpd]
WWW-Authenticate = Basic realm="couchdb"
enable_cors = true

[cors]
credentials = true
origins = app://obsidian.md,capacitor://localhost,http://localhost
methods = GET, PUT, POST, HEAD, DELETE
headers = accept, authorization, content-type, origin, referer
max_age = 3600
INIEOF
fi

ensure_secret COUCHDB_GEN_PASSWORD 20
ensure_secret COUCHDB_GEN_SECRET 32
COUCHDB_USER=${COUCHDB_USER:-admin}
[ -n "${COUCHDB_PASSWORD:-}" ] || COUCHDB_PASSWORD=$(secret COUCHDB_GEN_PASSWORD)
[ -n "${COUCHDB_SECRET:-}" ] || COUCHDB_SECRET=$(secret COUCHDB_GEN_SECRET)
[ -n "$COUCHDB_PASSWORD" ] || { log "could not make the admin password"; exit 1; }
export COUCHDB_SECRET

# The admin lives in its own file, written again on every start, so a changed
# COUCHDB_PASSWORD always wins (upstream's entrypoint only adds an admin to
# docker.ini once). CouchDB swaps the plain password for a hash on start.
# COUCHDB_USER/COUCHDB_PASSWORD are not passed on, so docker.ini gets none.
printf '; Written by IceStore on every start from COUCHDB_USER and the password.\n[admins]\n%s = %s\n' \
  "$COUCHDB_USER" "$COUCHDB_PASSWORD" > "$CONF/99-icestore-admin.ini"
chmod 0600 "$CONF/99-icestore-admin.ini"
ADMIN_USER=$COUCHDB_USER
ADMIN_PASS=$COUCHDB_PASSWORD
unset COUCHDB_USER COUCHDB_PASSWORD
chown -R couchdb:couchdb "$CONF" "$DATA"

cred_reset
cred_add "SERVER URI" "http://<your ZimaOS IP>:7918"
cred_add USER "$ADMIN_USER"
cred_add PASSWORD "$ADMIN_PASS"
cred_note "In Obsidian, LiveSync setup: Manual setup, CouchDB, with these values."
CRED_DELAY=8 /usr/local/lib/icestore/credentials.sh &

exec /docker-entrypoint.sh "$@"
