#!/bin/bash
# Starts one OpenEMR service for supervisord. Usage: openemr-svc <name>
set -euo pipefail
svc=${1:?usage: openemr-svc <name>}

wait_db() {
  deadline=$((SECONDS + 600))
  until mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
    [ "$SECONDS" -lt "$deadline" ] || { echo "[app] gave up waiting for MariaDB"; exit 1; }
    sleep 2
  done
}

case $svc in
  db)
    mkdir -p /run/mysqld
    chown mysql:mysql /run/mysqld
    exec setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir=/icestore/mysql \
      --bind-address=127.0.0.1 --port=3306 --socket=/run/mysqld/mysqld.sock \
      --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci
    ;;
  app)
    wait_db
    cd /var/www/localhost/htdocs/openemr
    exec ./openemr.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
