#!/bin/bash
# IceStore start script for Neko. Runs as root on every start:
#   - /icestore/secrets.env: admin and user passwords, made on the first
#     start. NEKO_MEMBER_MULTIUSER_ADMIN_PASSWORD / _USER_PASSWORD set in the
#     app settings win.
#   - NEKO_WEBRTC_NAT1TO1 still [ZIMAOS-IP-ADDRESS]: logged and dropped, so
#     Neko starts (video only works once the real IP is set).
#   - the Firefox profile folder belongs to the neko user.
# Then upstream's supervisord runs as before.
set -euo pipefail
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

STATE=/icestore
SECRETS=$STATE/secrets.env
mkdir -p "$STATE"
umask 077
touch "$SECRETS"
newpw() { head -c 48 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | cut -c1-"$1"; }
for name in ADMIN_PASSWORD USER_PASSWORD; do
  grep -q "^$name=" "$SECRETS" || echo "$name=$(newpw 16)" >> "$SECRETS"
done
umask 022
[ -n "${NEKO_MEMBER_MULTIUSER_ADMIN_PASSWORD:-}" ] || NEKO_MEMBER_MULTIUSER_ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
[ -n "${NEKO_MEMBER_MULTIUSER_USER_PASSWORD:-}" ] || NEKO_MEMBER_MULTIUSER_USER_PASSWORD=$(secret USER_PASSWORD)
export NEKO_MEMBER_MULTIUSER_ADMIN_PASSWORD NEKO_MEMBER_MULTIUSER_USER_PASSWORD

case ${NEKO_WEBRTC_NAT1TO1:-} in
  *"[ZIMAOS-IP-ADDRESS]"*|"")
    log "NEKO_WEBRTC_NAT1TO1 is not set: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, or the video stays black"
    unset NEKO_WEBRTC_NAT1TO1 ;;
esac

# ZimaOS passes settings someone left empty as empty strings: drop them so
# Neko uses its defaults.
for v in $(compgen -e | grep '^NEKO_'); do
  [ -n "${!v}" ] || unset "$v"
done

PROFILE=/home/neko/.mozilla/firefox/profile.default
mkdir -p "$PROFILE"
chown -R neko:neko /home/neko/.mozilla

[ -z "${AIO_DRY_RUN:-}" ] || exit 0

cred_reset
cred_add URL "http://<your ZimaOS IP>:7508"
cred_add "ADMIN PASSWORD" "$NEKO_MEMBER_MULTIUSER_ADMIN_PASSWORD"
cred_add "USER PASSWORD" "$NEKO_MEMBER_MULTIUSER_USER_PASSWORD"
cred_note "Type any display name and one of these passwords. The admin password gives full control."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/health &

exec "$@"
