#!/bin/bash
# Starts one Expensave service for supervisord. Usage: expensave-svc <name>
set -euo pipefail
svc=${1:?usage: expensave-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1

READY=/run/expensave-ready
db_up() { mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; }

case $svc in
  mariadb)
    exec setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults \
      --datadir=/data/mysql --socket=/run/mysqld/mysqld.sock \
      --bind-address=127.0.0.1 --port=3306 --pid-file=/run/mysqld/mysqld.pid
    ;;
  app)
    rm -f "$READY"
    deadline=$((SECONDS + 600))
    until db_up; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "gave up waiting for MariaDB"; exit 1; }
      sleep 2
    done
    # Upstream's own set-up: front-end config, secrets, migrations, sign-in keys.
    /boot.sh
    touch "$READY"
    exec /usr/sbin/apache2ctl -D FOREGROUND
    ;;
  queue)
    until [ -e "$READY" ]; do sleep 3; done
    cd /opt/expensave
    exec php bin/console messenger:consume --all -vv
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
