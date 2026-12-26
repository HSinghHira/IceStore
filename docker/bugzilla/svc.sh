#!/bin/bash
# Starts one Bugzilla service for supervisord. Usage: bugzilla-svc <name>
set -uo pipefail
case ${1:?} in
  mariadb)
    exec setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults \
      --datadir=/data/mysql --socket=/run/mysqld/mysqld.sock --bind-address=127.0.0.1 --port=3306 \
      --skip-name-resolve --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci ;;
  apache)
    for _ in $(seq 60); do
      mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
      sleep 1
    done
    mkdir -p /var/run/apache2 /var/lock/apache2
    exec apachectl -D FOREGROUND ;;
  *) echo "unknown service $1"; exit 1 ;;
esac
