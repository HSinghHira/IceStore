#!/bin/bash
# IceStore start script for REDAXO. Runs as root, once per start:
#
#   - /data/html: the whole site. The release is copied in on first start;
#     after that REDAXO updates itself and its add-ons there.
#   - /data/secrets.env: the database password, made on first start.
#   - MariaDB in /data/mysql with a redaxo database and user. REDAXO's
#     setup wizard comes with them filled in; they are also in the
#     CREDENTIALS box.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql" /run/mysqld
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 16
umask 022
DB_PASSWORD=$(secret DB_PASSWORD)

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ---- the site in /data/html ----
if [ ! -f "$DATA/html/index.php" ]; then
  log "first start: copying REDAXO into $DATA/html"
  mkdir -p "$DATA/html"
  cp -a /opt/redaxo/. "$DATA/html/"
fi
if [ ! -L /var/www/html ]; then
  rm -rf /var/www/html
  ln -s "$DATA/html" /var/www/html
fi
# Until setup has written its config.yml, REDAXO's defaults carry this
# install's database password, so the wizard comes with it filled in.
DEFAULTS=$DATA/html/redaxo/src/core/default.config.yml
if [ ! -f "$DATA/html/redaxo/data/core/config.yml" ] && [ -f "$DEFAULTS" ]; then
  sed -i "/^db:/,/^[a-z]/{0,/^        password: .*/s//        password: '$DB_PASSWORD'/}" "$DEFAULTS"
fi
chown -R www-data:www-data "$DATA/html"
chown -R mysql:mysql "$DATA/mysql" /run/mysqld

# ---- MariaDB: database and user ----
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
fi
setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql" \
  --socket=/run/mysqld/mysqld.sock --skip-networking --skip-name-resolve >/dev/null 2>&1 &
for _ in $(seq 120); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS redaxo CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'redaxo'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'redaxo'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON redaxo.* TO 'redaxo'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL
mariadb-admin --socket=/run/mysqld/mysqld.sock -u root shutdown
wait

cred_reset
cred_add URL "$(cred_url "${PUBLIC_URL:-http://localhost:7529}")/redaxo/"
cred_add "DATABASE HOST" "127.0.0.1"
cred_add "DATABASE NAME" "redaxo"
cred_add "DATABASE USER" "redaxo"
cred_add "DATABASE PASSWORD" "$DB_PASSWORD"
cred_note "REDAXO's setup wizard comes with this database filled in. Open it right away and make the admin account: until then anyone who can open the page can."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/redaxo/ &

exec "$@"
