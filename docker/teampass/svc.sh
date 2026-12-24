#!/bin/bash
# Starts one TeamPass service for the outer supervisord. Usage: teampass-svc <db|app>
set -euo pipefail
svc=${1:?usage: teampass-svc <db|app>}

case $svc in
  db)
    mkdir -p /run/mysqld
    chown mysql:mysql /run/mysqld
    # Upstream's MariaDB settings (docker/mariadb/custom.cnf), on the command line.
    exec setpriv --reuid=mysql --regid=mysql --init-groups \
      mariadbd --no-defaults --datadir=/icestore/mysql \
      --bind-address=127.0.0.1 --port=3306 --socket=/run/mysqld/mysqld.sock \
      --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci \
      --sql-mode=NO_ENGINE_SUBSTITUTION --max-allowed-packet=64M \
      --innodb-buffer-pool-size=128M --innodb-flush-log-at-trx-commit=2
    ;;
  app)
    deadline=$((SECONDS + 600))
    until mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[app] gave up waiting for MariaDB"; exit 1; }
      sleep 2
    done
    # Upstream's entrypoint (folders, permissions, database upgrades, removing
    # the installer once installed), then upstream's own supervisord with
    # php-fpm, nginx and cron.
    exec /docker-entrypoint.sh /usr/bin/supervisord -n -c /etc/supervisor/supervisord.conf
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
