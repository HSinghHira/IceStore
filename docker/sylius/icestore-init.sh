#!/bin/bash
# IceStore start script for Sylius.
#   - /data/secrets.env: APP_SECRET, the JWT passphrase, the database
#     password and ADMIN_PASSWORD (the first administrator's password), made
#     on the first start. /data/jwt and /data/encryption hold the API token
#     keys and the payment encryption key, also made once.
#   - /data/.env.local: Symfony's local settings, written on every start.
#   - First start: MariaDB data folder, the sylius database and user, the
#     tables, Sylius' demo shop (the "default" fixtures) and the first
#     administrator. The demo's own admin accounts get unknown passwords.
#   - /data/mysql, /data/media (product images).
set -eu
DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
APP=/var/www/sylius

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$DATA/mysql" "$DATA/jwt" "$DATA/encryption" /run/mysqld
[ -d "$DATA/media" ] || cp -a "$APP/public/media.dist" "$DATA/media"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret APP_SECRET 32
ensure_secret JWT_PASSPHRASE 24
ensure_secret ADMIN_PASSWORD 9
umask 022
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD="Ice-$(secret ADMIN_PASSWORD)"
: "${ADMIN_EMAIL:=admin@example.com}"
[ -n "${SYLIUS_PUBLIC_URL:-}" ] || SYLIUS_PUBLIC_URL=http://localhost:8493
case "$SYLIUS_PUBLIC_URL" in
  *"["*) log "SYLIUS_PUBLIC_URL still says [ZIMAOS-IP-ADDRESS]: set it to http://<your ZimaOS IP>:8493 in the app settings" ;;
esac
SYLIUS_PUBLIC_URL=${SYLIUS_PUBLIC_URL%/}
MARIADB_VERSION=$(mariadbd --version | grep -o '[0-9]*\.[0-9]*\.[0-9]*' | head -1)

# Symfony reads the real environment before .env.local, so app settings win.
cat > "$DATA/.env.local" <<ENV
APP_ENV=prod
APP_DEBUG=0
APP_SECRET=$(secret APP_SECRET)
DATABASE_URL="mysql://sylius:${DB_PASSWORD}@127.0.0.1:3306/sylius?serverVersion=${MARIADB_VERSION}-MariaDB&charset=utf8mb4"
JWT_PASSPHRASE=$(secret JWT_PASSPHRASE)
SYLIUS_PAYMENT_ENCRYPTION_KEY_PATH=/data/encryption/payment.key
DEFAULT_URI=${SYLIUS_PUBLIC_URL}
MAILER_DSN=${MAILER_DSN:-null://null}
ENV
chmod 640 "$DATA/.env.local"
chown root:www-data "$DATA/.env.local"
chown -R mysql:mysql "$DATA/mysql" /run/mysqld
chown -R www-data:www-data "$DATA/media" "$DATA/jwt" "$DATA/encryption" "$APP/var"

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
CREATE DATABASE IF NOT EXISTS sylius CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'sylius'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'sylius'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON sylius.* TO 'sylius'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL
cd "$APP"
asweb() { setpriv --reuid=www-data --regid=www-data --clear-groups "$@"; }
asweb php bin/console cache:clear --no-warmup -n >/dev/null
[ -s "$DATA/encryption/payment.key" ] || asweb php bin/console sylius:payment:generate-key -n
asweb php bin/console lexik:jwt:generate-keypair --skip-if-exists -n
if [ "$first" = 1 ]; then
  log "first start: creating the tables and the demo shop"
  asweb php bin/console doctrine:migrations:migrate -n --allow-no-migration
  asweb php bin/console sylius:fixtures:load default -n
  hash() { asweb php bin/console security:hash-password "$1" 'Sylius\Component\Core\Model\AdminUser' -n \
    | sed -n 's/^ *Password hash *\([^ ]*\).*/\1/p'; }
  H_ADMIN=$(hash "$ADMIN_PASSWORD")
  H_OTHER=$(hash "$(openssl rand -hex 24)")
  mariadb --socket=/run/mysqld/mysqld.sock -uroot sylius <<SQL
UPDATE sylius_admin_user SET password='${H_OTHER}';
UPDATE sylius_admin_user SET email='${ADMIN_EMAIL}', email_canonical=LOWER('${ADMIN_EMAIL}'),
  username='admin', username_canonical='admin', password='${H_ADMIN}' WHERE username='sylius';
SQL
else
  asweb php bin/console doctrine:migrations:migrate -n --allow-no-migration
fi
asweb php bin/console cache:warmup -n >/dev/null
mariadb-admin --socket=/run/mysqld/mysqld.sock -uroot shutdown
for _ in $(seq 1 30); do [ -S /run/mysqld/mysqld.sock ] || break; sleep 1; done

cred_reset
cred_add URL "${SYLIUS_PUBLIC_URL}/admin"
cred_add USER admin
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "You can also sign in with ${ADMIN_EMAIL}. The password is also saved in /DATA/AppData/sylius/data/secrets.env (ADMIN_PASSWORD, with Ice- in front). It is used only when the administrator is made on the first start."

exec "$@"
