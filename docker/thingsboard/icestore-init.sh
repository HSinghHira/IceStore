#!/bin/bash
# IceStore start script for ThingsBoard. Runs as root on every start:
#
#   - /data belongs to the thingsboard user; a fresh bind folder is owned by root.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/data/icestore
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

if [ "$(stat -c %U /data)" != thingsboard ]; then
  log "giving /data to thingsboard"
  chown -R thingsboard:thingsboard /data
fi
chown thingsboard "/proc/$$/fd/1" "/proc/$$/fd/2"

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7770")"
cred_add "TENANT EMAIL" "tenant@thingsboard.org"
cred_add "TENANT PASSWORD" "tenant"
cred_add "SYSTEM ADMIN EMAIL" "sysadmin@thingsboard.org"
cred_add "SYSTEM ADMIN PASSWORD" "sysadmin"
cred_note "These are ThingsBoard's demo logins. Change both passwords straight away in your profile."

/usr/local/lib/icestore/credentials.sh http://127.0.0.1:9090/login &
exec setpriv --reuid=thingsboard --regid=thingsboard --init-groups start-tb.sh
