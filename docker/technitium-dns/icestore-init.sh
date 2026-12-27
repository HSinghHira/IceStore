#!/bin/sh
# IceStore start script for Technitium DNS Server. Runs once per start:
#
#   - DNS_SERVER_ADMIN_PASSWORD: set in the app settings wins; blank means
#     the one in /etc/dns/.icestore-admin-password, made on first start.
#     Technitium only reads it when it makes its config the first time
#     (upstream's default password is "admin"), so after that the password
#     is whatever you set in the web console.
#   - Blank variables are dropped, so Technitium uses its defaults
#     (ZimaOS passes settings left empty as empty strings).
#
# Then upstream's command runs, unchanged.
set -eu

CONF=/etc/dns
PASS_FILE=$CONF/.icestore-admin-password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$CONF"
umask 077
FIRST=
[ -e "$CONF/dns.config" ] || FIRST=1
if [ -n "${DNS_SERVER_ADMIN_PASSWORD:-}" ]; then
  :
elif [ -s "$PASS_FILE" ]; then
  DNS_SERVER_ADMIN_PASSWORD=$(cat "$PASS_FILE")
else
  head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  DNS_SERVER_ADMIN_PASSWORD=$(cat "$PASS_FILE")
  log "first start: made the admin password in $PASS_FILE."
fi
export DNS_SERVER_ADMIN_PASSWORD
umask 022

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add URL "http://<your ZimaOS IP>:7540"
cred_add USER admin
cred_add PASSWORD "$DNS_SERVER_ADMIN_PASSWORD"
if [ -n "$FIRST" ]; then
  cred_note "Set on this first start. Change it in the web console after you sign in."
else
  cred_note "This is the first password. If you changed it in the web console, use yours."
fi
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:5380/ &

exec "$@"
