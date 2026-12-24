#!/bin/bash
# IceStore start script for code-server. Runs as root on every start:
#
#   - /home/coder belongs to coder (1000); a fresh bind folder is owned by root.
#   - the sign-in password is made on the first start and kept in
#     /home/coder/.local/share/icestore/secrets.env. A PASSWORD or
#     HASHED_PASSWORD set in the app settings wins.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/home/coder/.local/share/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret ADMIN_PASSWORD_MADE 12

# ---- app settings ----
if [ -z "${PASSWORD:-}" ] && [ -z "${HASHED_PASSWORD:-}" ]; then PASSWORD=$(secret ADMIN_PASSWORD_MADE); fi
export PASSWORD HOME=/home/coder USER=coder

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

[ "$(stat -c %u /home/coder)" = 1000 ] || { log "giving /home/coder to coder (1000)"; chown 1000:1000 /home/coder; }
for d in .config .local .local/share; do
  mkdir -p "/home/coder/$d"
  chown 1000:1000 "/home/coder/$d"
done
chown 1000 "/proc/$$/fd/1" "/proc/$$/fd/2"

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7767")"
cred_add "PASSWORD" "${PASSWORD:-the HASHED_PASSWORD you set}"

/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/healthz &
cd /home/coder
exec setpriv --reuid=1000 --regid=1000 --init-groups /usr/bin/entrypoint.sh --bind-addr 0.0.0.0:8080 .
