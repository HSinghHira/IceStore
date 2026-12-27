#!/bin/sh
# IceStore start script for Keycloak (the image's entrypoint; runs as root):
#
#   - KC_BOOTSTRAP_ADMIN_PASSWORD set in the app settings wins; blank means
#     the one in /opt/keycloak/data/.icestore-secrets.env, made on first
#     start. Keycloak only uses it while the master realm has no admin.
#   - runs `kc.sh start` (production mode) over plain http with the built-in
#     file database (KC_DB=dev-file) in the data folder, so no outside
#     database is needed; set KC_DB and its KC_DB_* settings to use one
#   - arguments from the compose command are passed on
set -eu

DATA=/opt/keycloak/data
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
[ -n "${KC_BOOTSTRAP_ADMIN_PASSWORD:-}" ] || KC_BOOTSTRAP_ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
export KC_BOOTSTRAP_ADMIN_PASSWORD
export KC_BOOTSTRAP_ADMIN_USERNAME="${KC_BOOTSTRAP_ADMIN_USERNAME:-admin}"
export KC_DB="${KC_DB:-dev-file}"
export KC_HTTP_ENABLED="${KC_HTTP_ENABLED:-true}"
export KC_HOSTNAME_STRICT="${KC_HOSTNAME_STRICT:-false}"
export KC_HEALTH_ENABLED="${KC_HEALTH_ENABLED:-true}"

cred_reset
cred_add URL "http://<your ZimaOS IP>:8108/admin/"
cred_add USERNAME "$KC_BOOTSTRAP_ADMIN_USERNAME"
cred_add PASSWORD "$KC_BOOTSTRAP_ADMIN_PASSWORD"
cred_note "This is a temporary admin from the first start. Make a real admin user, then delete this one."
cred_note "Also saved in /DATA/AppData/keycloak/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh &

exec /opt/keycloak/bin/kc.sh start "$@"
