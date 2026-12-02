#!/bin/bash
# IceStore start script for ownCloud Server. Runs as root, once per start:
#
#   - OWNCLOUD_ADMIN_PASSWORD: blank means the one in
#     /mnt/data/.icestore-admin-password, made on first start (upstream's
#     default would be "admin"). ownCloud uses it only when it installs.
#   - OWNCLOUD_DOMAIN: the address you open ownCloud at. Its host (and
#     host:port) are trusted; while it still has [ZIMAOS-IP-ADDRESS],
#     localhost is used and the log says so.
#   - Every blank variable is dropped, so ownCloud uses its default.
# Then upstream's entrypoint runs ownCloud.
set -euo pipefail

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p /mnt/data
f=/mnt/data/.icestore-admin-password
PASSWORD_SET=
if [ -n "${OWNCLOUD_ADMIN_PASSWORD:-}" ]; then
  PASSWORD_SET=1
else
  if [ ! -s "$f" ]; then
    (umask 077; head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$f.tmp" && mv "$f.tmp" "$f")
    echo "[icestore] first start: made the admin password ($f)"
  fi
  OWNCLOUD_ADMIN_PASSWORD=$(cat "$f")
fi
OWNCLOUD_ADMIN_USERNAME=${OWNCLOUD_ADMIN_USERNAME:-admin}
export OWNCLOUD_ADMIN_USERNAME OWNCLOUD_ADMIN_PASSWORD

OWNCLOUD_DOMAIN=${OWNCLOUD_DOMAIN:-[ZIMAOS-IP-ADDRESS]:7103}
case $OWNCLOUD_DOMAIN in
  *"[ZIMAOS-IP-ADDRESS]"*)
    echo "[icestore] OWNCLOUD_DOMAIN is still $OWNCLOUD_DOMAIN: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like 192.168.1.20:7103. Until then ownCloud only accepts http://localhost:7103."
    OWNCLOUD_DOMAIN=${OWNCLOUD_DOMAIN//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
host=${OWNCLOUD_DOMAIN%%:*}
OWNCLOUD_TRUSTED_DOMAINS=${OWNCLOUD_TRUSTED_DOMAINS:-$host,$OWNCLOUD_DOMAIN,localhost}
export OWNCLOUD_DOMAIN OWNCLOUD_TRUSTED_DOMAINS

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "$(cred_url "http://$OWNCLOUD_DOMAIN")"
cred_add USERNAME "$OWNCLOUD_ADMIN_USERNAME"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in OWNCLOUD_ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$OWNCLOUD_ADMIN_PASSWORD"
  cred_note "Also saved in /DATA/AppData/owncloud/data/.icestore-admin-password"
fi
cred_note "ownCloud uses it on the first install only; change it later in ownCloud."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/status.php &

exec /usr/bin/entrypoint "$@"
