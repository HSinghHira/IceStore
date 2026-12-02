#!/bin/bash
# Starts one EspoCRM service for supervisord. Usage: espocrm-svc <db|app|daemon>
set -euo pipefail
svc=${1:?usage: espocrm-svc <db|app>}

case $svc in
  db)
    mkdir -p /run/mysqld
    chown mysql:mysql /run/mysqld
    exec setpriv --reuid=mysql --regid=mysql --init-groups \
      mariadbd --datadir=/icestore/mysql \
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

    # Upstream's own start command.
    exec docker-entrypoint.sh apache2-foreground
    ;;
  daemon)
    # EspoCRM's job daemon (upstream runs it as a second container): cron
    # jobs, email fetching and reminders. Waits until the install is done.
    until [ -s /var/www/html/data/config-internal.php ]; do sleep 10; done
    cd /var/www/html
    exec setpriv --reuid=www-data --regid=www-data --init-groups /usr/local/bin/php /var/www/html/daemon.php
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
