#!/bin/bash
# IceStore start script for Codeman.
#   - CODEMAN_PASSWORD comes from the app settings, else from
#     /home/codeman/.icestore-secrets.env (made on the first start).
#   - The dashboard listens on 0.0.0.0:3000; Codeman accepts any bare IP
#     address as the host, and CODEMAN_ALLOWED_HOSTS adds domain names.
#   - The home folder and /cases (bind folders ZimaOS makes as root) are given
#     to the user codeman, then the dashboard runs as that user.
set -eu
SECRETS=/home/codeman/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p /home/codeman /cases
if [ -z "${CODEMAN_PASSWORD:-}" ]; then
  umask 077
  touch "$SECRETS"
  ensure_secret CODEMAN_PASSWORD 18
  umask 022
  CODEMAN_PASSWORD=$(secret CODEMAN_PASSWORD)
  from="Also saved in /DATA/AppData/codeman/home/.icestore-secrets.env (CODEMAN_PASSWORD)."
else
  from="This is the password set in the app settings."
fi
: "${CODEMAN_USERNAME:=admin}"
export CODEMAN_PASSWORD CODEMAN_USERNAME
export CODEMAN_HOST=0.0.0.0 CODEMAN_PORT=3000 CODEMAN_CASES_PATH=/cases

chown codeman:codeman /home/codeman /cases
[ -f "$SECRETS" ] && chown codeman:codeman "$SECRETS"
find /home/codeman /cases -maxdepth 1 ! -user codeman -exec chown -R codeman:codeman {} + 2>/dev/null || true

cred_reset
cred_add URL "http://<your ZimaOS IP>:8487"
cred_add USER "$CODEMAN_USERNAME"
cred_add PASSWORD "$CODEMAN_PASSWORD"
cred_note "$from"
# The dashboard answers 401 without a sign-in, so the banner's wait signs in.
/usr/local/lib/icestore/credentials.sh \
  "http://$(printf %s "$CODEMAN_USERNAME" | jq -sRr @uri):$(printf %s "$CODEMAN_PASSWORD" | jq -sRr @uri)@127.0.0.1:3000/api/status" &

chown codeman "/proc/$$/fd/1" "/proc/$$/fd/2" || true
exec setpriv --reuid=codeman --regid=codeman --init-groups "$@"
