#!/bin/bash
# Starts one SuiteCRM service for supervisord. Usage: suitecrm-svc <name>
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
    exec apache2-foreground ;;
  cron)
    # SuiteCRM's scheduler (workflows, email, reminders) every minute.
    while true; do
      sleep 60
      [ -f /data/html/public/legacy/config.php ] || continue
      setpriv --reuid=www-data --regid=www-data --init-groups php -f /data/html/public/legacy/cron.php >/dev/null 2>&1 || true
    done ;;
  *) echo "unknown service $1"; exit 1 ;;
esac
