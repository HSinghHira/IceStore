#!/bin/bash
# Starts one HumHub service for supervisord. Usage: humhub-svc <name>
set -euo pipefail
svc=${1:?usage: humhub-svc <name>}

case $svc in
  mariadb)
    exec mariadbd --user=mysql --datadir=/icestore/mysql --bind-address=127.0.0.1 --port=3306 \
      --socket=/run/mysqld/mysqld.sock --skip-name-resolve
    ;;
  app)
    deadline=$((SECONDS + 600))
    until mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[humhub] gave up waiting for MariaDB"; exit 1; }
      sleep 2
    done
    cd /app
    exec docker-php-entrypoint /docker-entrypoint.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
