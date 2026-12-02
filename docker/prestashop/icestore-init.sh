#!/bin/bash
# IceStore start script for PrestaShop. Runs as root, once per start:
#
#   - /icestore/secrets.env: the database password and this install's secrets,
#     made on first start. A secret set in the app settings wins.
#   - the database settings point PrestaShop at the MariaDB inside this container.
#   - Every other blank variable is dropped, so PrestaShop uses its default.
#   - first start: the database and its user.
#
# Then supervisord runs the database and PrestaShop (svc.sh).
set -euo pipefail

DATA=/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD
ensure_secret ADMIN_PASSWORD_MADE 32
[ -n "${ADMIN_PASSWORD_MADE:-}" ] || ADMIN_PASSWORD_MADE=$(secret ADMIN_PASSWORD_MADE)
export ADMIN_PASSWORD_MADE
ensure_secret ADMIN_FOLDER_MADE 32
[ -n "${ADMIN_FOLDER_MADE:-}" ] || ADMIN_FOLDER_MADE=$(secret ADMIN_FOLDER_MADE)
export ADMIN_FOLDER_MADE


# ---- PrestaShop settings ----
export DB_SERVER=127.0.0.1
export DB_PORT=3306
export DB_NAME=prestashop
export DB_USER=prestashop
export DB_PASSWD="$DB_PASSWORD"
export PS_INSTALL_AUTO=1
export PS_FOLDER_ADMIN=${PS_FOLDER_ADMIN:-admin${ADMIN_FOLDER_MADE:0:8}}
export ADMIN_MAIL=${ADMIN_MAIL:-admin@example.com}
PASSWORD_SET=
if [ -n "${ADMIN_PASSWD:-}" ]; then PASSWORD_SET=1; else ADMIN_PASSWD=${ADMIN_PASSWORD_MADE:0:20}; fi
export ADMIN_PASSWD
PS_DOMAIN=${PS_DOMAIN:-[ZIMAOS-IP-ADDRESS]:7102}
case $PS_DOMAIN in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PS_DOMAIN is still $PS_DOMAIN: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like 192.168.1.20:7102, before the first start. Until then the shop is installed for localhost."
    PS_DOMAIN=${PS_DOMAIN//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export PS_DOMAIN

# ---- every other blank variable: PrestaShop's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- database ----
chown -R mysql:mysql "$DATA/mysql"
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --auth-root-authentication-method=socket \
    --skip-test-db > /dev/null
  mkdir -p /run/mysqld
  chown mysql:mysql /run/mysqld
  setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --datadir="$DATA/mysql" \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  for _ in $(seq 60); do
    mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
    sleep 1
  done
  mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE IF NOT EXISTS prestashop CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'prestashop'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'prestashop'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON prestashop.* TO 'prestashop'@'127.0.0.1';
GRANT ALL PRIVILEGES ON prestashop.* TO 'prestashop'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready"
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add SHOP "$(cred_url "http://$PS_DOMAIN")"
cred_add "ADMIN PAGE" "$(cred_url "http://$PS_DOMAIN/$PS_FOLDER_ADMIN")"
cred_add EMAIL "$ADMIN_MAIL"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in ADMIN_PASSWD)"
else
  cred_add PASSWORD "$ADMIN_PASSWD"
fi
cred_note "PrestaShop uses these on the first install only; change the password later in the back office."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
