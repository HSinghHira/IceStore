#!/bin/bash
# Starts one YAFFA service for supervisord. Usage: yaffa-svc <name>
set -euo pipefail
svc=${1:?usage: yaffa-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1

db_up() { mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; }

case $svc in
  mariadb)
    exec setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults \
      --datadir=/data/mysql --socket=/run/mysqld/mysqld.sock \
      --bind-address=127.0.0.1 --port=3306 --pid-file=/run/mysqld/mysqld.pid
    ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server \
      --bind 127.0.0.1 --port 6379 --dir /data/redis --save 60 1 --protected-mode yes
    ;;
  app)
    deadline=$((SECONDS + 600))
    until db_up; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "gave up waiting for MariaDB"; exit 1; }
      sleep 2
    done
    # Upstream's entrypoint: APP_KEY, migrations, then Apache.
    cd /var/www/html
    RUNS_SCHEDULER=FALSE exec sh /usr/local/bin/entrypoint.sh
    ;;
  scheduler)
    # After the app has migrated and answers, like upstream's depends_on.
    until curl -fs -o /dev/null http://127.0.0.1/; do sleep 5; done
    cd /var/www/html
    RUNS_SCHEDULER=TRUE exec sh /usr/local/bin/entrypoint.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
