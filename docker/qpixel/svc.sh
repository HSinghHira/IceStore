#!/bin/bash
# Starts one QPixel service for supervisord. Usage: qpixel-svc <name>
set -uo pipefail
. /data/secrets.env
case ${1:?} in
  mariadb)
    exec setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults \
      --datadir=/data/mysql --socket=/run/mysqld/mysqld.sock --bind-address=127.0.0.1 --port=3306 \
      --skip-name-resolve --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server /etc/redis/icestore.conf ;;
  web)
    for _ in $(seq 60); do
      mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
      sleep 1
    done
    cd /opt/qpixel && rm -f tmp/pids/server.pid
    export SECRET_KEY_BASE DB_PASSWORD REDIS_PASSWORD
    exec setpriv --reuid=qpixel --regid=qpixel --init-groups bundle exec rails server -b 0.0.0.0 -p 8080 ;;
  *) echo "unknown service $1"; exit 1 ;;
esac
