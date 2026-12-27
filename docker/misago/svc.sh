#!/bin/bash
# Starts one Misago service for supervisord. Usage: misago-svc <name>
set -uo pipefail
set -a; . /data/secrets.env; set +a
PGBIN=$(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1)
as_misago() { exec setpriv --reuid=misago --regid=misago --init-groups "$@"; }
wait_db() {
  for _ in $(seq 60); do
    "$PGBIN/pg_isready" -q -h 127.0.0.1 && return 0
    sleep 1
  done
}
case ${1:?} in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" -D /data/postgresql \
      -c listen_addresses=127.0.0.1 -c unix_socket_directories=/run/postgresql ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server /etc/redis/icestore.conf ;;
  web)
    wait_db
    cd /opt/misago
    as_misago gunicorn devproject.wsgi:application --bind 127.0.0.1:8000 \
      --workers "${WEB_WORKERS:-3}" --timeout 120 --access-logfile - ;;
  worker)
    wait_db
    cd /opt/misago
    as_misago celery -A devproject worker --loglevel "${CELERY_LOG_LEVEL:-warning}" --concurrency 2 ;;
  nginx)
    exec nginx -g 'daemon off;' ;;
  maintenance)
    # Upstream's daily cron jobs (misago_docker's cron file), once a day.
    wait_db
    cd /opt/misago
    while sleep 86400; do
      for c in deletemarkedusers prunecategories buildactivepostersranking clearattachments \
               clearreadtracker clearsessions clearsocial invalidatebans removeoldips \
               deleteinactiveusers expireuserdatadownloads prepareuserdatadownloads; do
        setpriv --reuid=misago --regid=misago --init-groups python manage.py "$c" || true
      done
    done ;;
  *) echo "unknown service $1"; exit 1 ;;
esac
