#!/bin/bash
# Starts one Dolibarr service for supervisord. Usage: dolibarr-svc <db|app>
set -euo pipefail
svc=${1:?usage: dolibarr-svc <db|app>}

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
    # Upstream's own start script: writes conf.php, creates the tables on the
    # first start (and upgrades them after a new version), then runs Apache.
    exec /usr/local/bin/docker-run.sh apache2-foreground
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
