#!/bin/bash
# IceStore start script for Drupal. Runs as root on every start:
#
#   - empty web/sites, modules, themes and profiles folders are filled from
#     /opt/drupal-defaults and given to www-data.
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

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

for d in sites modules themes profiles; do
  mkdir -p "/opt/drupal/web/$d"
  if [ -z "$(ls -A "/opt/drupal/web/$d")" ]; then
    log "filling web/$d from the image"
    cp -a "/opt/drupal-defaults/$d/." "/opt/drupal/web/$d/"
  fi
  [ "$(stat -c %U "/opt/drupal/web/$d")" = www-data ] || chown -R www-data:www-data "/opt/drupal/web/$d"
done

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7775")"
cred_note "Open the address above, follow the installer and pick SQLite as the database."

/usr/local/lib/icestore/credentials.sh http://127.0.0.1:80/ &
cd /opt/drupal
exec docker-php-entrypoint apache2-foreground
