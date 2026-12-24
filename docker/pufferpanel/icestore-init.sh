#!/bin/sh
# IceStore start script for PufferPanel. Does what upstream's entrypoint does
# (db upgrade, then run) and, once, makes the admin account:
#   - PUFFERPANEL_ADMIN_EMAIL: the admin's email (and sign-in name).
#   - PUFFERPANEL_ADMIN_PASSWORD: its password; blank means a random one,
#     saved in /var/lib/pufferpanel/.admin-password.
# After the first start the account is PufferPanel's own: change the
# password in PufferPanel.
set -eu

DATA=/var/lib/pufferpanel
MARK=$DATA/.icestore-admin
PASS_FILE=$DATA/.admin-password
log() { echo "[icestore] $*"; }

mkdir -p "$DATA/servers" "$DATA/binaries" "$DATA/cache" /var/log/pufferpanel

/pufferpanel/bin/pufferpanel db upgrade || {
  code=$?
  [ "$code" -eq 9 ] || exit "$code"
}

EMAIL=${PUFFERPANEL_ADMIN_EMAIL:-}
case "$EMAIL" in ""|CHANGEME*) EMAIL=admin@example.com ;; esac

if [ ! -e "$MARK" ]; then
  umask 077
  if [ -n "${PUFFERPANEL_ADMIN_PASSWORD:-}" ]; then
    printf '%s' "$PUFFERPANEL_ADMIN_PASSWORD" > "$PASS_FILE"
  else
    head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$PASS_FILE"
  fi
  if /pufferpanel/bin/pufferpanel user add --name admin --email "$EMAIL" \
       --password "$(cat "$PASS_FILE")" --admin; then
    printf '%s\n' "$EMAIL" > "$MARK"
    log "first start: made the admin account $EMAIL"
  else
    log "could not make the admin account; it will be tried again on the next start"
  fi
fi
unset PUFFERPANEL_ADMIN_PASSWORD

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7721"
cred_add EMAIL "$(cat "$MARK" 2>/dev/null || echo "$EMAIL")"
if [ -s "$PASS_FILE" ]; then
  cred_add PASSWORD "$(cat "$PASS_FILE")"
  cred_note "Set on the first start. If you changed it in PufferPanel since, use your own."
fi
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/ &

exec /pufferpanel/bin/pufferpanel run
