#!/bin/bash
# IceStore start script for Bar Assistant. Runs as root, once per start:
#
#   - /data/secrets.env: APP_KEY and MEILI_MASTER_KEY, made on first start.
#   - /data/meili is the Meilisearch index; the API's storage (SQLite
#     database, uploads, backups) is its own bind folder.
#   - Salt Rim's config.js points at /bar and /search on whatever address
#     the browser used, so no address has to be set.
#   - APP_URL comes from PUBLIC_URL (links in emails); image links are
#     relative (/bar/uploads/...) and work on any address.
#   - every blank variable is dropped, so Bar Assistant uses its default.
#
# Then upstream's entrypoint starts s6: Meilisearch, the API's setup
# (migrations, search keys), php-fpm, nginx.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/meili"
umask 077
touch "$SECRETS"
ensure_b64 APP_KEY 32
ensure_secret MEILI_MASTER_KEY 24
export APP_KEY="base64:$(secret APP_KEY)"
export MEILI_MASTER_KEY=$(secret MEILI_MASTER_KEY)
export MEILISEARCH_KEY=$MEILI_MASTER_KEY
umask 022

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7486}
export APP_URL="${PUBLIC_URL%/}/bar"
[ -n "${ALLOW_REGISTRATION:-}" ] || export ALLOW_REGISTRATION=true

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# The API keeps its files in storage/bar-assistant, its own bind folder
# (upstream's image declares it a volume).
chown -R www-data:www-data /var/www/cocktails/storage/bar-assistant "$DATA/meili"

# Salt Rim reads its settings from config.js; build it from the browser's
# own address instead of a fixed one.
cfg=/opt/salt-rim/config.js
cat > "$cfg" <<JS
window.srConfig = {}
window.srConfig.VERSION = "$(sed -n 's/.*VERSION = "\(.*\)".*/\1/p' /opt/salt-rim.config.tpl 2>/dev/null || true)"
window.srConfig.API_URL = window.location.origin + "/bar";
window.srConfig.MEILISEARCH_URL = window.location.origin + "/search";
window.srConfig.DEFAULT_LOCALE = "${DEFAULT_LOCALE:-}";
window.srConfig.ENV = "production";
window.srConfig.MAILS_ENABLED = "${MAILS_ENABLED:-false}" === 'true';
window.srConfig.BILLING_ENABLED = false;
window.srConfig.ALLOW_REGISTRATION = "${ALLOW_REGISTRATION}";
window.srConfig.REDIRECT_TO_SSO = "${REDIRECT_TO_SSO:-false}" === 'true';
JS
h=$(md5sum "$cfg" | cut -c1-12)
sed -i -E "s#src=\"/config\.js(\?v=[0-9a-f]*)?\"#src=\"/config.js?v=$h\"#" /opt/salt-rim/index.html

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Open it and choose Register to make your account. The first account owns the first bar."
cred_note "Set ALLOW_REGISTRATION to false in the app settings afterwards to stop others signing up."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/bar/api/server/version &

exec docker-php-serversideup-entrypoint "$@"
