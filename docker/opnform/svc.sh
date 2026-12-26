#!/bin/bash
# Starts one OpnForm service for supervisord. Usage: opnform-svc <name>
set -euo pipefail
svc=${1:?usage: opnform-svc <name>}
PGBIN=/usr/libexec/postgresql18
APP=/usr/share/nginx/html

wait_api() {
  # The API's setup (migrations, keys) runs once in the "api" program and
  # leaves this flag; the workers wait for it.
  until [ -e /run/opnform-ready ]; do sleep 2; done
}

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server \
      --bind 127.0.0.1 --port 6379 --dir /data/redis --appendonly yes --save ""
    ;;
  api)
    rm -f /run/opnform-ready
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do sleep 2; done
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE opnform PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd "$APP"
    # Upstream's entrypoint: PHP settings, storage, migrations, keys, then
    # php-fpm. The flag tells the workers the database is ready.
    ( until php ./artisan migrate:status >/dev/null 2>&1 && [ -s storage/oauth-public.key ]; do sleep 3; done
      touch /run/opnform-ready ) &
    exec /usr/local/bin/opnform-entrypoint php-fpm -F
    ;;
  worker)
    wait_api; cd "$APP"
    exec setpriv --reuid=www-data --regid=www-data --init-groups php artisan queue:work
    ;;
  country-worker)
    wait_api; cd "$APP"
    exec setpriv --reuid=www-data --regid=www-data --init-groups php artisan queue:work --queue=form-view-country --timeout=30
    ;;
  scheduler)
    wait_api; cd "$APP"
    setpriv --reuid=www-data --regid=www-data --init-groups php artisan app:scheduler-status --mode=record || true
    exec setpriv --reuid=www-data --regid=www-data --init-groups php artisan schedule:work
    ;;
  client)
    cd /opt/opnform-client
    exec setpriv --reuid=www-data --regid=www-data --init-groups node ./server/index.mjs
    ;;
  nginx)
    exec nginx -g 'daemon off;'
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
