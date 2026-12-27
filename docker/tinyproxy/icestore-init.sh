#!/bin/sh
# IceStore start script for Tinyproxy. Runs as root, once per start:
#
#   - AUTH_USER: blank means "proxy".
#   - AUTH_PASSWORD: set in the app settings wins; blank means the one in
#     /data/.icestore-password, made on first start.
#   - The config is written fresh on every start from the settings (upstream
#     only writes it when it is missing).
#
# Then upstream's start command runs as the tinyproxy user (57981).
set -eu

PASS_FILE=/data/.icestore-password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /data
umask 077
if [ -n "${AUTH_PASSWORD:-}" ]; then
  :
elif [ -s "$PASS_FILE" ]; then
  AUTH_PASSWORD=$(cat "$PASS_FILE")
else
  head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  AUTH_PASSWORD=$(cat "$PASS_FILE")
  log "first start: made the proxy password in $PASS_FILE."
fi
umask 022
AUTH_USER=${AUTH_USER:-proxy}
export AUTH_USER AUTH_PASSWORD
rm -f /etc/tinyproxy/tinyproxy.conf

cred_reset
cred_add PROXY "http://<your ZimaOS IP>:7594"
cred_add USERNAME "$AUTH_USER"
cred_add PASSWORD "$AUTH_PASSWORD"
cred_note "Set this as the HTTP and HTTPS proxy in your browser or system settings."
cred_note "Also saved in /DATA/AppData/tinyproxy/data/.icestore-password"
/usr/local/lib/icestore/credentials.sh &

exec su-exec 57981:57981 /bin/sh -c 'set -eu;     CONFIG='\''/etc/tinyproxy/tinyproxy.conf'\'';     if [ ! -f "$CONFIG"  ]; then         cp /etc/tinyproxy/tinyproxy.default.conf "$CONFIG";         sed -i "s|^Allow |#Allow |" "$CONFIG";         [    "$PORT" != "8888" ]                              && sed -i "s|^Port 8888|Port $PORT|" "$CONFIG";         [ -z "$DISABLE_VIA_HEADER" ]                          || sed -i "s|^#DisableViaHeader .*|DisableViaHeader Yes|" "$CONFIG";         [ -z "$STAT_HOST" ]                                   || sed -i "s|^#StatHost .*|StatHost \"${STAT_HOST}\"|" "$CONFIG";         [ -z "$MAX_CLIENTS" ]                                 || sed -i "s|^MaxClients .*|MaxClients $MAX_CLIENTS|" "$CONFIG";         [ -z "$ALLOWED_NETWORKS" ]                            || for network in $ALLOWED_NETWORKS; do echo "Allow $network" >> "$CONFIG"; done;         [ -z "$LOG_LEVEL" ]                                   || sed -i "s|^LogLevel .*|LogLevel ${LOG_LEVEL}|" "$CONFIG";         [ -z "$TIMEOUT" ]                                     || sed -i "s|^Timeout .*|Timeout ${TIMEOUT}|" "$CONFIG";         [ -z "$AUTH_USER" ] || [ -z "$AUTH_PASSWORD" ]        || sed -i "s|^#BasicAuth .*|BasicAuth ${AUTH_USER} ${AUTH_PASSWORD}|" "$CONFIG";         [ -z "$AUTH_USER" ] || [ ! -f "$AUTH_PASSWORD_FILE" ] || sed -Ei "s|^#?BasicAuth .*|BasicAuth ${AUTH_USER} $(cat "$AUTH_PASSWORD_FILE")|" "$CONFIG";         sed -i '\''s|^LogFile |# LogFile |'\'' "$CONFIG";     fi;     exec /usr/bin/tinyproxy -d;'
