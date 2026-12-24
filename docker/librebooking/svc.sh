#!/bin/bash
# Starts one LibreBooking service for supervisord. Usage: librebooking-svc <name>
set -euo pipefail
svc=${1:?usage: librebooking-svc <name>}

case $svc in
  mariadb)
    exec mariadbd --user=mysql --datadir=/data/mysql --bind-address=127.0.0.1 --port=3306 \
      --socket=/run/mysqld/mysqld.sock --skip-name-resolve
    ;;
  app)
    deadline=$((SECONDS + 600))
    until mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[librebooking] gave up waiting for MariaDB"; exit 1; }
      sleep 2
    done
    cd /var/www/html
    exec setpriv --reuid=www-data --regid=root --clear-groups /usr/local/bin/entrypoint.sh apache2-foreground
    ;;
  jobs)
    until mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do sleep 2; done
    cd /var/www/html
    sleep 30
    exec setpriv --reuid=www-data --regid=root --clear-groups /usr/local/bin/supercronic /config/lb-jobs-cron
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
