#!/bin/bash
# IceStore start script for GlobaLeaks. Runs as root on every start:
#
#   - /var/globaleaks belongs to globaleaks (1000); a fresh bind folder is owned by root.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/var/globaleaks/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

if [ "$(stat -c %u /var/globaleaks)" != 1000 ]; then
  log "giving /var/globaleaks to globaleaks (1000)"
  chown -R 1000:1000 /var/globaleaks
fi
chmod 700 "$DATA"
chown 0:0 "$DATA"
chown 1000 "/proc/$$/fd/1" "/proc/$$/fd/2"

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7772")"
cred_note "Open the address above and follow the setup wizard."

/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/ &
# GlobaLeaks listens on :: (IPv6 and IPv4); on hosts without IPv6 that fails, so use 0.0.0.0 there.
BIND=()
[ -e /proc/net/if_inet6 ] || BIND=(--ip 0.0.0.0)
exec setpriv --reuid=1000 --regid=1000 --init-groups /usr/bin/python3 /usr/bin/globaleaks --working-path=/var/globaleaks/ -n "${BIND[@]}"
