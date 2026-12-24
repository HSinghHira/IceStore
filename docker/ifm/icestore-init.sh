#!/bin/sh
# IceStore start script for IFM.
#
#   - /config/secrets.env: the admin password, made on the first start.
#     ADMIN_PASSWORD from the app settings wins when it is set.
#   - Sign-in is on (IFM_AUTH=1) with user ADMIN_USER (default admin) and that
#     password, hashed with bcrypt into IFM_AUTH_SOURCE. Set IFM_AUTH_SOURCE
#     yourself (an LDAP or htpasswd source) to manage sign-in on your own,
#     or IFM_AUTH=0 to turn it off.
#   - PHP's built-in server runs as root, like ZimaOS's own Files app, so it
#     can change every file under /DATA. Set PUID/PGID to run as that user.
set -eu

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /config
SECRETS=/config/secrets.env
umask 077
touch "$SECRETS"
ensure_secret ADMIN_PASSWORD_GEN 9
umask 022

[ -n "${ADMIN_USER:-}" ] || ADMIN_USER=admin
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD_GEN)
[ -n "$ADMIN_PASSWORD" ] || { log "could not make the admin password"; exit 1; }
[ -n "${IFM_AUTH:-}" ] || IFM_AUTH=1
export IFM_AUTH

cred_reset
cred_add URL "http://<your ZimaOS IP>:7453"
if [ -z "${IFM_AUTH_SOURCE:-}" ]; then
  hash=$(ICESTORE_PW="$ADMIN_PASSWORD" php -r 'echo password_hash(getenv("ICESTORE_PW"), PASSWORD_BCRYPT);')
  IFM_AUTH_SOURCE="inline;${ADMIN_USER}:${hash}"
  export IFM_AUTH_SOURCE
  if [ "$IFM_AUTH" = 0 ]; then
    cred_note "Sign-in is off (IFM_AUTH=0): anyone who can reach the port can change your files."
  else
    cred_add USER "$ADMIN_USER"
    cred_add PASSWORD "$ADMIN_PASSWORD"
  fi
else
  cred_note "Sign-in uses your own IFM_AUTH_SOURCE."
fi

# Empty variables from the app settings mean "use IFM's default".
for v in $(env | sed -n 's/^\(IFM_[A-Z_]*\)=$/\1/p'); do unset "$v"; done

uid=${PUID:-0}
gid=${PGID:-$uid}
case "$uid$gid" in *[!0-9]*) log "PUID/PGID must be numbers"; exit 1 ;; esac
mkdir -p /var/www

/usr/local/lib/icestore/credentials.sh http://127.0.0.1/ &
exec su-exec "$uid:$gid" /usr/local/bin/php -c /usr/local/share/webapps/ifm/php.ini \
  -S 0.0.0.0:80 -t /usr/local/share/webapps/ifm
