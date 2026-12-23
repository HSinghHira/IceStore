#!/bin/bash
# IceStore start script for MediaWiki. Runs as root, then hands over to
# the official image's entrypoint (Apache with PHP).
#
#   - first start: maintenance/install with SQLite in /data/sqlite,
#     LocalSettings.php in /data, uploads in /data/images, and the admin
#     password from ADMIN_PASSWORD or made and kept in /data/.admin_password.
#   - later starts: maintenance/update, for new MediaWiki versions.
set -euo pipefail

DATA=/data
PASS_FILE=$DATA/.admin_password
CONF=$DATA/LocalSettings.php
cd /var/www/html

mkdir -p "$DATA/sqlite" "$DATA/images"
# Uploads folder: start from the image's own (its .htaccess and README).
if [ -z "$(ls -A "$DATA/images")" ]; then
  cp -a /var/www/images.dist/. "$DATA/images/"
fi

ADMIN_USER=${ADMIN_USER:-Admin}
PASSWORD_SET=
if [ -n "${ADMIN_PASSWORD:-}" ]; then
  PASSWORD_SET=1
elif [ -s "$PASS_FILE" ]; then
  ADMIN_PASSWORD=$(cat "$PASS_FILE")
else
  ( umask 077; php -r 'echo bin2hex(random_bytes(10));' > "$PASS_FILE" )
  ADMIN_PASSWORD=$(cat "$PASS_FILE")
  echo "[icestore] first start: made the admin password in /data/.admin_password."
fi

if [ -n "${AIO_DRY_RUN:-}" ]; then
  echo "[icestore] dry run: folders in place, admin $ADMIN_USER"
  exit 0
fi

if [ ! -s "$CONF" ]; then
  echo "[icestore] first start: installing the wiki"
  tmp=$(mktemp -d)
  pf=$(mktemp)
  printf '%s' "$ADMIN_PASSWORD" > "$pf"
  php maintenance/run.php install --confpath "$tmp" --dbtype sqlite \
    --dbpath "$DATA/sqlite" --dbname "${MW_DB_NAME:-my_wiki}" \
    --server http://localhost --scriptpath "" \
    --lang "${WIKI_LANG:-en}" --passfile "$pf" --with-extensions \
    "${WIKI_NAME:-My Wiki}" "$ADMIN_USER"
  rm -f "$pf"
  cat >> "$tmp/LocalSettings.php" <<'PHP'

# IceStore: follow the address the wiki is opened on (IP or name).
$wgServer = WebRequest::detectServer();
# IceStore: your own additions can go in /data/extra.php.
if ( is_file( '/data/extra.php' ) ) {
	require_once '/data/extra.php';
}
PHP
  mv "$tmp/LocalSettings.php" "$CONF"
  rmdir "$tmp" 2>/dev/null || true
else
  echo "[icestore] updating the database for this MediaWiki version"
  # The official image ships newer library versions than its composer.lock
  # lists, which the updater would stop on.
  php maintenance/run.php update --quick --skip-external-dependencies
fi

chown -R www-data:www-data "$DATA/sqlite" "$DATA/images"
chown www-data:www-data "$CONF"

echo "############### CREDENTIALS ################"
echo "# URL:       http://<your ZimaOS IP>:7414"
echo "# User name: $ADMIN_USER"
echo "# Password:  $ADMIN_PASSWORD"
[ -n "$PASSWORD_SET" ] || echo "# Also saved in /DATA/AppData/mediawiki/data/.admin_password"
echo "# Only used for the first admin. Change it under Preferences after you sign in."
echo "############################################"

exec docker-php-entrypoint "$@"
