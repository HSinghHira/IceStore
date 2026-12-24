#!/bin/bash
# Mautic for IceStore: first-start setup, then supervisord.
#   /data/secrets.env   per-install secrets (made once, keep this file)
#   /data/mysql         MariaDB
# Mautic's own folders (config, media files and images, logs) are separate
# bind mounts, the same ones upstream's compose file uses.
set -eu
DATA=/data
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql"

# ---- secrets, made once per install ----
SECRETS=$DATA/secrets.env
touch "$SECRETS"; chmod 600 "$SECRETS"
ensure_secret MAUTIC_DB_PASSWORD_GEN 24
ensure_secret MAUTIC_ADMIN_PASSWORD_GEN 12

# Blank settings (ZimaOS passes them as empty strings) keep the defaults.
for name in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$name"
done

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7790}
PUBLIC_URL=${PUBLIC_URL%/}
export PUBLIC_URL
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*)
    log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7790, in the app settings. Mautic puts this address in emails and tracking links."
    ;;
esac

export MAUTIC_DB_HOST=127.0.0.1 MAUTIC_DB_PORT=3306 MAUTIC_DB_DATABASE=mautic MAUTIC_DB_USER=mautic
export MAUTIC_DB_PASSWORD=$(secret MAUTIC_DB_PASSWORD_GEN)
export MAUTIC_MESSENGER_DSN_EMAIL=${MAUTIC_MESSENGER_DSN_EMAIL:-doctrine://default}
export MAUTIC_MESSENGER_DSN_HIT=${MAUTIC_MESSENGER_DSN_HIT:-doctrine://default}
export ADMIN_USERNAME=${ADMIN_USERNAME:-admin}
export ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
if [ -n "${ADMIN_PASSWORD:-}" ]; then
  password_note="the one you set in ADMIN_PASSWORD"
else
  ADMIN_PASSWORD=$(secret MAUTIC_ADMIN_PASSWORD_GEN)
  password_note=""
fi
export ADMIN_PASSWORD

# ---- optional settings (README variables), upstream defaults ----
export PHP_INI_VALUE_DATE_TIMEZONE=${TZ:-UTC}
export PHP_INI_VALUE_MEMORY_LIMIT=${PHP_INI_VALUE_MEMORY_LIMIT:-512M}
export PHP_INI_VALUE_UPLOAD_MAX_FILESIZE=${PHP_INI_VALUE_UPLOAD_MAX_FILESIZE:-512M}
export PHP_INI_VALUE_POST_MAX_FILESIZE=${PHP_INI_VALUE_POST_MAX_FILESIZE:-512M}
export PHP_INI_VALUE_MAX_EXECUTION_TIME=${PHP_INI_VALUE_MAX_EXECUTION_TIME:-300}
export DOCKER_MAUTIC_WORKERS_CONSUME_EMAIL=${DOCKER_MAUTIC_WORKERS_CONSUME_EMAIL:-1}
export DOCKER_MAUTIC_WORKERS_CONSUME_HIT=${DOCKER_MAUTIC_WORKERS_CONSUME_HIT:-1}
export DOCKER_MAUTIC_WORKERS_CONSUME_FAILED=${DOCKER_MAUTIC_WORKERS_CONSUME_FAILED:-1}

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  env | grep -E '^(PUBLIC_URL|ADMIN_USERNAME|ADMIN_EMAIL|MAUTIC_DB_HOST|PHP_INI_VALUE_DATE_TIMEZONE|DOCKER_MAUTIC_WORKERS_CONSUME_EMAIL)=' | sort
  exit 0
fi

# ---- MariaDB: first start makes the database ----
mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld
chown -R mysql:mysql "$DATA/mysql"
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --no-defaults --user=mysql --datadir="$DATA/mysql" --auth-root-authentication-method=socket >/dev/null
fi
mariadbd --no-defaults --user=mysql --datadir="$DATA/mysql" --socket=/run/mysqld/mysqld.sock \
  --skip-networking --pid-file=/run/mysqld/init.pid &
for _ in $(seq 60); do
  mariadb-admin --no-defaults --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
# Keeps the mautic user's password in step with secrets.env on every start.
mariadb --no-defaults --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS mautic CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'mautic'@'127.0.0.1' IDENTIFIED BY '${MAUTIC_DB_PASSWORD}';
ALTER USER 'mautic'@'127.0.0.1' IDENTIFIED BY '${MAUTIC_DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'mautic'@'localhost' IDENTIFIED BY '${MAUTIC_DB_PASSWORD}';
ALTER USER 'mautic'@'localhost' IDENTIFIED BY '${MAUTIC_DB_PASSWORD}';
GRANT ALL PRIVILEGES ON mautic.* TO 'mautic'@'127.0.0.1';
GRANT ALL PRIVILEGES ON mautic.* TO 'mautic'@'localhost';
FLUSH PRIVILEGES;
SQL
mariadb-admin --no-defaults --socket=/run/mysqld/mysqld.sock -u root shutdown
wait || true

# ---- CREDENTIALS banner ----
cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add USERNAME "$ADMIN_USERNAME"
cred_add PASSWORD "$ADMIN_PASSWORD"
[ -n "$password_note" ] && cred_note "This is $password_note."
cred_note "Change the password after you sign in. If you changed it there, use yours."

log "starting MariaDB and Mautic (web, cron and worker)"
exec supervisord -c /etc/supervisor/icestore.conf
