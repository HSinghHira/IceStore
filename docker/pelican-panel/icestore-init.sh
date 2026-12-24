#!/bin/bash
# IceStore start script for Pelican Panel. Runs as root on every start:
#
#   - /pelican-data and /var/www/html/plugins belong to www-data.
#   - APP_URL with [ZIMAOS-IP-ADDRESS] still in it: localhost is used and the
#     log says what to set.
#   - the app key is made by upstream's entrypoint in /pelican-data/.env.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/run/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----

# ---- app settings ----
APP_URL=${APP_URL:-http://[ZIMAOS-IP-ADDRESS]:7785}
case $APP_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "APP_URL is still $APP_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7785. Until then the panel only works at http://localhost:7785."
    APP_URL=${APP_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export APP_URL BEHIND_PROXY=true XDG_DATA_HOME=/pelican-data
export APP_ENV=${APP_ENV:-production} APP_DEBUG=${APP_DEBUG:-false} MAIL_DRIVER=${MAIL_DRIVER:-log}

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p /pelican-data /var/www/html/plugins /var/www/html/storage/logs/supervisord
chown -R www-data: /pelican-data /var/www/html/plugins /var/www/html/storage/logs
chown www-data "/proc/$$/fd/1" "/proc/$$/fd/2"

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7785")"
cred_add "INSTALLER" "$APP_URL/installer"
cred_note "Open the installer once, keep SQLite and make your admin account."

/usr/local/lib/icestore/credentials.sh http://127.0.0.1:80/up &
cd /var/www/html
exec setpriv --reuid=www-data --regid=www-data --init-groups /bin/ash /entrypoint.sh supervisord -n -c /etc/supervisord.conf
