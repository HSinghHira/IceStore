#!/bin/bash
# Starts one Moodle service for supervisord. Usage: moodle-svc <name>
set -euo pipefail
svc=${1:?usage: moodle-svc <name>}

PGBIN=/usr/lib/postgresql/17/bin

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  cron)
    until curl -fsS -o /dev/null http://127.0.0.1:80/login/index.php; do sleep 3; done
    cd /var/www/html
    exec setpriv --reuid=0 --regid=0 --init-groups setpriv --reuid=www-data --regid=www-data --init-groups sh -c 'while true; do php /var/www/html/admin/cli/cron.php --keep-alive=0 >/dev/null; sleep 60; done'
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[moodle] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE moodle PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /var/www/html
    chown 0:0 "/proc/$$/fd/1" "/proc/$$/fd/2" || true
    exec setpriv --reuid=0 --regid=0 --init-groups apache2-foreground
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
