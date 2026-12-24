#!/bin/bash
# IceStore start script for Koel. Runs as root on every start:
#
#   - /var/www/html/.env is a link to /data/koel.env; koel:init fills in the
#     app key on the first start.
#   - Koel uses SQLite at /data/koel.sqlite.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----

# ---- app settings ----
export DB_CONNECTION=sqlite-persistent DB_DATABASE=/data/koel.sqlite MEDIA_PATH=${MEDIA_PATH:-/music}

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

touch "$DATA/koel.env" "$DATA/koel.sqlite"
ln -sfn "$DATA/koel.env" /var/www/html/.env
chown www-data:www-data "$DATA" "$DATA/koel.env" "$DATA/koel.sqlite"
chmod 700 "$DATA"
chown root:root "$SECRETS"
for d in /var/www/html/storage/app/public/images /var/www/html/storage/search-indexes /music; do
  mkdir -p "$d"
  [ "$(stat -c %U "$d")" = www-data ] || chown www-data:www-data "$d"
done

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7781")"
cred_add "EMAIL" "admin@koel.dev"
cred_add "PASSWORD" "KoelIsCool"
cred_note "This is Koel's default login. Change the email and the password straight away in your profile."

/usr/local/lib/icestore/credentials.sh http://127.0.0.1:80/ &
cd /var/www/html
exec koel-entrypoint apache2-foreground
