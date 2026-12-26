#!/bin/bash
# IceStore start script for OpenCart. Runs as root, once per start:
#
#   - /data/html: the whole shop. The release is copied in on first start;
#     after that extensions and themes are installed there.
#   - /data/secrets.env: the database password and the admin's first
#     password, made on first start.
#   - MariaDB in /data/mysql with an opencart database and user.
#   - first start: upstream's install/cli_install.php installs the shop
#     (admin user "admin", email ADMIN_EMAIL), then the install folder is
#     removed, as OpenCart asks.
#   - every start: PUBLIC_URL is written into config.php and
#     admin/config.php. OpenCart builds every link and asset address from
#     it, so it must be the address you open the shop at; while it still
#     has [ZIMAOS-IP-ADDRESS], localhost is used and the log says so.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PORT=7530
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
WEB=$DATA/html

mkdir -p "$DATA/mysql" /run/mysqld
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 16
ensure_secret ADMIN_PASSWORD 8
umask 022
DB_PASSWORD=$(secret DB_PASSWORD)
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}

PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:$PORT}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:$PORT. OpenCart builds every link from it."
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
SHOP_URL="${PUBLIC_URL%/}/"

# ---- the shop in /data/html ----
if [ ! -f "$WEB/index.php" ]; then
  log "first start: copying OpenCart into $WEB"
  mkdir -p "$WEB"
  cp -a /opt/opencart/. "$WEB/"
  cp "$WEB/config-dist.php" "$WEB/config.php"
  cp "$WEB/admin/config-dist.php" "$WEB/admin/config.php"
fi
if [ ! -L /var/www/html ]; then
  rm -rf /var/www/html
  ln -s "$WEB" /var/www/html
fi
chown -R www-data:www-data "$WEB"
chown -R mysql:mysql "$DATA/mysql" /run/mysqld

# ---- MariaDB: database and user ----
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
fi
setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql" \
  --socket=/run/mysqld/mysqld.sock --bind-address=127.0.0.1 --port=3306 --skip-name-resolve >/dev/null 2>&1 &
for _ in $(seq 120); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS opencart CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'opencart'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'opencart'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON opencart.* TO 'opencart'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL

# ---- first start: install the shop ----
if [ -f "$WEB/install/cli_install.php" ] && ! grep -q "DB_PASSWORD', '.\+'" "$WEB/config.php"; then
  log "first start: installing OpenCart"
  ( cd "$WEB/install" && setpriv --reuid=www-data --regid=www-data --init-groups php cli_install.php install \
      --username admin --email "$ADMIN_EMAIL" --password "$ADMIN_PASSWORD" \
      --http_server "$SHOP_URL" --language en-gb \
      --db_driver mysqli --db_hostname 127.0.0.1 --db_username opencart --db_password "$DB_PASSWORD" \
      --db_database opencart --db_port 3306 --db_prefix oc_ ) | tail -5
fi
if grep -q "DB_PASSWORD', '.\+'" "$WEB/config.php" && [ -d "$WEB/install" ]; then
  rm -rf "$WEB/install"
fi
mariadb-admin --socket=/run/mysqld/mysqld.sock -u root shutdown
wait

# ---- every start: the shop's address ----
sed -i "s#^define('HTTP_SERVER', '.*');#define('HTTP_SERVER', '${SHOP_URL}');#" "$WEB/config.php"
sed -i "s#^define('HTTP_SERVER', '.*');#define('HTTP_SERVER', '${SHOP_URL}admin/');#; s#^define('HTTP_CATALOG', '.*');#define('HTTP_CATALOG', '${SHOP_URL}');#" "$WEB/admin/config.php"

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")/admin/"
cred_add USER "admin"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "This is the admin's first password, made for your install. Change it in the admin under Users."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/ &

exec "$@"
