#!/bin/bash
# Starts one Leantime service for supervisord. Usage: leantime-svc <db|app>
set -euo pipefail
svc=${1:?usage: leantime-svc <db|app>}

case $svc in
  db)
    mkdir -p /run/mysqld
    chown mysql:mysql /run/mysqld
    exec setpriv --reuid=mysql --regid=mysql --init-groups \
      mariadbd --no-defaults --datadir=/icestore/mysql \
      --bind-address=127.0.0.1 --port=3306 --socket=/run/mysqld/mysqld.sock \
      --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci
    ;;
  app)
    deadline=$((SECONDS + 600))
    until mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[app] gave up waiting for MariaDB"; exit 1; }
      sleep 2
    done
    cd /var/www/html

    # Upstream's supervisord runs as www-data and logs to /dev/stdout; the
    # pipes supervisord hands us belong to root, so give them to www-data.
    chown www-data "/proc/$$/fd/1" "/proc/$$/fd/2"
    # Upstream's own start command.
    exec setpriv --reuid=www-data --regid=www-data --init-groups /start.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
