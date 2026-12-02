#!/bin/bash
# IceStore start script for Joomla. Runs as root, once per start:
#
#   - /icestore/secrets.env: the database password and this install's secrets,
#     made on first start. A secret set in the app settings wins.
#   - the database settings point Joomla at the MariaDB inside this container.
#   - Every other blank variable is dropped, so Joomla uses its default.
#   - first start: the database and its user.
#
# Then supervisord runs the database and Joomla (svc.sh).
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


# ---- Joomla settings ----
export JOOMLA_DB_TYPE=mysqli
export JOOMLA_DB_HOST=127.0.0.1
export JOOMLA_DB_USER=joomla
export JOOMLA_DB_PASSWORD="$DB_PASSWORD"
export JOOMLA_DB_NAME=joomla
# Upstream installs Joomla by itself when these five are set.
export JOOMLA_SITE_NAME=${JOOMLA_SITE_NAME:-My Joomla site}
export JOOMLA_ADMIN_USER=${JOOMLA_ADMIN_USER:-Administrator}
export JOOMLA_ADMIN_USERNAME=${JOOMLA_ADMIN_USERNAME:-admin}
export JOOMLA_ADMIN_EMAIL=${JOOMLA_ADMIN_EMAIL:-admin@example.com}
PASSWORD_SET=
if [ -n "${JOOMLA_ADMIN_PASSWORD:-}" ]; then PASSWORD_SET=1; else JOOMLA_ADMIN_PASSWORD=$ADMIN_PASSWORD_MADE; fi
export JOOMLA_ADMIN_PASSWORD

# ---- every other blank variable: Joomla's default ----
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
CREATE DATABASE IF NOT EXISTS joomla CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'joomla'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'joomla'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON joomla.* TO 'joomla'@'127.0.0.1';
GRANT ALL PRIVILEGES ON joomla.* TO 'joomla'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready"
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7089/administrator")"
cred_add USERNAME "$JOOMLA_ADMIN_USERNAME"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in JOOMLA_ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$JOOMLA_ADMIN_PASSWORD"
  cred_note "Also saved in /DATA/AppData/joomla/icestore/secrets.env (ADMIN_PASSWORD_MADE)"
fi
cred_note "Joomla uses these only for the first install; change the password later in Joomla."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
