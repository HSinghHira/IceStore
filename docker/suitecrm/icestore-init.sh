#!/bin/bash
# IceStore start script for SuiteCRM. Runs as root, once per start:
#
#   - /data/html: the whole CRM. The release is copied in on first start;
#     uploads, custom modules and the config stay there.
#   - /data/secrets.env: the database password and the admin's first
#     password, made on first start.
#   - MariaDB in /data/mysql with a suitecrm database and user.
#   - first start: upstream's `bin/console suitecrm:app:install` installs
#     the CRM (admin user "admin").
#   - every start: PUBLIC_URL is written into SuiteCRM's site_url (links
#     in emails and some pages use it); while it still has
#     [ZIMAOS-IP-ADDRESS], localhost is used and the log says so.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PORT=7533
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

PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:$PORT}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:$PORT. Links in emails use it."
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
SITE_URL=${PUBLIC_URL%/}

# ---- the CRM in /data/html ----
if [ ! -f "$WEB/bin/console" ]; then
  log "first start: copying SuiteCRM into $WEB"
  mkdir -p "$WEB"
  cp -a /opt/suitecrm/. "$WEB/"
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
CREATE DATABASE IF NOT EXISTS suitecrm CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER IF NOT EXISTS 'suitecrm'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'suitecrm'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON suitecrm.* TO 'suitecrm'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL

# ---- first start: install the CRM ----
if [ ! -f "$WEB/public/legacy/config.php" ]; then
  log "first start: installing SuiteCRM (a few minutes)"
  ( cd "$WEB" && setpriv --reuid=www-data --regid=www-data --init-groups php bin/console suitecrm:app:install \
      -u admin -p "$ADMIN_PASSWORD" -U suitecrm -P "$DB_PASSWORD" -H 127.0.0.1 -Z 3306 -N suitecrm \
      -S "$SITE_URL" -d no ) 2>&1 | tail -5
fi
mariadb-admin --socket=/run/mysqld/mysqld.sock -u root shutdown
wait

# ---- every start: the CRM's address ----
if [ -f "$WEB/public/legacy/config.php" ]; then
  sed -i "s#^\(\s*'site_url' => \)'.*',#\1'${SITE_URL}',#" "$WEB/public/legacy/config.php"
fi

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add USER "admin"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "This is the admin's first password, made for your install. Change it in SuiteCRM under Profile, Password."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/ &

exec "$@"
