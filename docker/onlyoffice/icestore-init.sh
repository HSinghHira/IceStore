#!/bin/bash
# IceStore start script for ONLYOFFICE Docs. Runs as root, then hands over to
# upstream's /app/ds/run-document-server.sh:
#
#   - JWT_SECRET: one set in the app settings is used and saved; blank means
#     the saved one, or a new one on first start
#     (/var/lib/onlyoffice/.icestore-jwt-secret). It is printed in the log so
#     you can paste it into Nextcloud, Seafile and other apps.
#   - Every blank variable is dropped, so ONLYOFFICE uses its default.
set -euo pipefail

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p /var/lib/onlyoffice
f=/var/lib/onlyoffice/.icestore-jwt-secret
if [ -n "${JWT_SECRET:-}" ]; then
  (umask 077; printf '%s' "$JWT_SECRET" > "$f.tmp" && mv "$f.tmp" "$f")
elif [ ! -s "$f" ]; then
  # (tr -dc ... < /dev/urandom | head dies of SIGPIPE under pipefail)
  (umask 077; head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$f.tmp" && mv "$f.tmp" "$f")
  echo "[icestore] first start: made the JWT secret ($f)"
fi
JWT_SECRET=$(cat "$f")
[ -n "$JWT_SECRET" ] || { echo "[icestore] could not make the JWT secret"; exit 1; }
export JWT_SECRET

echo "[icestore] ============================ CREDENTIALS ============================"
echo "[icestore] JWT SECRET: $JWT_SECRET"
echo "[icestore] Paste it into the ONLYOFFICE settings of Nextcloud or your other app."
echo "[icestore] Also saved in /DATA/AppData/onlyoffice/lib/.icestore-jwt-secret"
echo "[icestore] ====================================================================="

exec /app/ds/run-document-server.sh "$@"
