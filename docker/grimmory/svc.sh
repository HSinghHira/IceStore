#!/bin/bash
# Starts one Grimmory service for supervisord. Usage: grimmory-svc <db|app>
set -euo pipefail
svc=${1:?usage: grimmory-svc <db|app>}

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
    cd /

    # Upstream's own start command.
    exec /usr/local/bin/entrypoint.sh java --enable-native-access=ALL-UNNAMED --enable-preview -XX:-UseBASE64Intrinsics -jar /app/app.jar
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
