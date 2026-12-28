#!/bin/bash
# IceStore start script for Aimeos.
#   - /data/secrets.env: APP_KEY, the database password and ADMIN_PASSWORD
#     (the first administrator's password), made on the first start.
#   - /data/.env: Laravel's settings file, written on every start from the
#     app settings (variables set there win) and those secrets.
#   - First start: MariaDB data folder, the aimeos database and user, the
#     tables, the shop setup (with demo products unless AIMEOS_DEMO_DATA is
#     false) and the administrator.
#   - /data/mysql, /data/storage (Laravel's storage), /data/media (uploads).
set -eu
DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
APP=/var/www/html

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$DATA/mysql" "$DATA/media" /run/mysqld
[ -d "$DATA/storage" ] || cp -a "$APP/storage.dist" "$DATA/storage"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASSWORD 9
grep -q '^APP_KEY=' "$SECRETS" || echo "APP_KEY=base64:$(openssl rand -base64 32)" >> "$SECRETS"
umask 022
DB_PASSWORD=$(secret DB_PASSWORD)
APP_KEY_V=$(grep '^APP_KEY=' "$SECRETS" | cut -d= -f2-)
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD="Ice-$(secret ADMIN_PASSWORD)"
: "${ADMIN_EMAIL:=admin@example.com}"
[ -n "${APP_URL:-}" ] || APP_URL=http://localhost:8490
case "$APP_URL" in
  *"["*) log "APP_URL still says [ZIMAOS-IP-ADDRESS]: set it to http://<your ZimaOS IP>:8490 in the app settings" ;;
esac
APP_URL=${APP_URL%/}

# Laravel reads the real environment before .env, so app settings win; .env
# holds this install's secrets and the fixed parts.
cat > "$DATA/.env" <<ENV
APP_NAME="${APP_NAME:-Aimeos}"
APP_ENV=production
APP_KEY=${APP_KEY_V}
APP_DEBUG=false
APP_URL=${APP_URL}
LOG_CHANNEL=stderr
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=aimeos
DB_USERNAME=aimeos
DB_PASSWORD=${DB_PASSWORD}
CACHE_DRIVER=file
SESSION_DRIVER=file
QUEUE_CONNECTION=sync
SHOP_MULTILOCALE=${SHOP_MULTILOCALE:-false}
SHOP_MULTISHOP=false
SHOP_REGISTRATION=${SHOP_REGISTRATION:-false}
SHOP_PERMISSION=admin
MAIL_MAILER=${MAIL_MAILER:-smtp}
MAIL_HOST=${MAIL_HOST:-127.0.0.1}
MAIL_PORT=${MAIL_PORT:-587}
ENV
chmod 640 "$DATA/.env"
chown root:www-data "$DATA/.env"
chown -R mysql:mysql "$DATA/mysql" /run/mysqld
chown -R www-data:www-data "$DATA/storage" "$DATA/media"

# ---- MariaDB (a setup copy; supervisord runs it afterwards) ----
first=0
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: making the MariaDB data folder"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
  first=1
fi
mariadbd --user=mysql --datadir="$DATA/mysql" --bind-address=127.0.0.1 --port=3306 \
  --socket=/run/mysqld/mysqld.sock --skip-name-resolve >/tmp/mariadb-setup.log 2>&1 &
for _ in $(seq 1 60); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock -uroot ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb --socket=/run/mysqld/mysqld.sock -uroot <<SQL
CREATE DATABASE IF NOT EXISTS aimeos CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'aimeos'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'aimeos'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON aimeos.* TO 'aimeos'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL
cd "$APP"
asweb() { setpriv --reuid=www-data --regid=www-data --clear-groups "$@"; }
asweb php artisan migrate --force
if [ "$first" = 1 ]; then
  log "first start: setting up the shop and the administrator"
  if [ "${AIMEOS_DEMO_DATA:-true}" = false ]; then
    asweb php artisan aimeos:setup
  else
    asweb php artisan aimeos:setup --option=setup/default/demo:1
  fi
  asweb php artisan aimeos:account "$ADMIN_EMAIL" --password="$ADMIN_PASSWORD" --super --admin
else
  asweb php artisan aimeos:setup
fi
asweb php artisan config:clear >/dev/null || true
mariadb-admin --socket=/run/mysqld/mysqld.sock -uroot shutdown
for _ in $(seq 1 30); do [ -S /run/mysqld/mysqld.sock ] || break; sleep 1; done

cred_reset
cred_add URL "${APP_URL}/admin"
cred_add USER "$ADMIN_EMAIL"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "Also saved in /DATA/AppData/aimeos/data/secrets.env (ADMIN_PASSWORD, with Ice- in front). It is used only when the administrator is made on the first start."

exec "$@"
