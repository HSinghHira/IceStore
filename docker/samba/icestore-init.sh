#!/bin/sh
# IceStore start script for Samba. PASS from the app settings wins; blank (or
# upstream's default "secret") means the password made on the first start and
# kept in /config/secrets.env. Then upstream's samba.sh runs.
set -eu

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /config
SECRETS=/config/secrets.env
umask 077
touch "$SECRETS"
ensure_secret PASS_GEN 9
umask 022

case "${PASS:-}" in
  ""|secret) PASS=$(secret PASS_GEN) ;;
esac
[ -n "$PASS" ] || { log "could not make the password"; exit 1; }
[ -n "${USER:-}" ] || USER=samba
[ -n "${NAME:-}" ] || NAME=Shared
export PASS USER NAME

cred_reset
cred_add SHARE "smb://<your ZimaOS IP>:7455/$NAME"
cred_add USER "$USER"
if [ -s /etc/samba/users.conf ] && grep -q '[^[:space:]]' /etc/samba/users.conf; then
  cred_note "Users come from your users.conf; the password above is not used."
else
  cred_add PASSWORD "$PASS"
fi
cred_note "Windows: net use S: \\\\<your ZimaOS IP>\\$NAME /TCPPORT:7455"
CRED_DELAY=8 /usr/local/lib/icestore/credentials.sh &

exec "$@"
