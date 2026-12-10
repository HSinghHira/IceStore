#!/bin/bash
# Starts PostgreSQL or Redis for supervisord, or (start/stop) runs them for
# a while before supervisord takes over. Usage: mediacms-svc <name>
set -euo pipefail
svc=${1:?usage: mediacms-svc <name>}

PGBIN=/usr/lib/postgresql/17/bin
PGDATA=/data/postgres
as() { local u=$1; shift; setpriv --reuid="$u" --regid="$u" --init-groups "$@"; }
REDIS_ARGS=(--bind 127.0.0.1 --port 6379 --dir /data/redis --appendonly yes --save 60 100 --protected-mode yes)

case $svc in
  postgres)
    exec as postgres "$PGBIN/postgres" -D "$PGDATA" -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  redis)
    exec as redis redis-server "${REDIS_ARGS[@]}"
    ;;
  start)
    # For upstream's migrations (prestart.sh), before supervisord runs.
    as postgres "$PGBIN/pg_ctl" -D "$PGDATA" -w -t 120 \
      -o "-c listen_addresses=127.0.0.1 -c port=5432 -c unix_socket_directories=/run/postgresql" start >/dev/null
    as redis redis-server "${REDIS_ARGS[@]}" --daemonize yes >/dev/null
    for _ in $(seq 60); do redis-cli -h 127.0.0.1 ping >/dev/null 2>&1 && break; sleep 1; done
    ;;
  stop)
    redis-cli -h 127.0.0.1 shutdown >/dev/null 2>&1 || true
    as postgres "$PGBIN/pg_ctl" -D "$PGDATA" -w -t 120 stop >/dev/null || true
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
