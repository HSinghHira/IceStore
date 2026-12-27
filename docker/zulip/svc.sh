#!/bin/bash
# Starts or stops the services Zulip needs beside it. Usage:
#   zulip-svc start-all | stop-all     (the start script, before supervisord)
#   zulip-svc postgres|rabbitmq|redis|memcached   (supervisord programs)
set -uo pipefail
PGBIN=/usr/lib/postgresql/16/bin
PGDATA=/data/postgresql
SOCK=/var/run/postgresql
export RABBITMQ_MNESIA_BASE=/data/rabbitmq/mnesia RABBITMQ_LOG_BASE=/data/rabbitmq/log \
  RABBITMQ_NODENAME=rabbit@localhost RABBITMQ_NODE_IP_ADDRESS=127.0.0.1 \
  ERL_EPMD_ADDRESS=127.0.0.1 RABBITMQ_DIST_PORT=25672
pg()   { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
rmq()  { setpriv --reuid=rabbitmq --regid=rabbitmq --init-groups env HOME=/var/lib/rabbitmq "$@"; }
case ${1:?} in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" -D "$PGDATA" \
      -c listen_addresses=127.0.0.1 -c unix_socket_directories="$SOCK" ;;
  rabbitmq)
    exec setpriv --reuid=rabbitmq --regid=rabbitmq --init-groups env HOME=/var/lib/rabbitmq rabbitmq-server ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server /etc/redis/icestore.conf ;;
  memcached)
    exec setpriv --reuid=memcache --regid=memcache --init-groups memcached -S -l 127.0.0.1 -p 11211 -m 128 ;;
  start-all)
    pg "$PGBIN/pg_ctl" -D "$PGDATA" -w -o "-c listen_addresses=127.0.0.1 -c unix_socket_directories=$SOCK" start >/dev/null
    setpriv --reuid=redis --regid=redis --init-groups redis-server /etc/redis/icestore.conf --daemonize yes >/dev/null
    setpriv --reuid=memcache --regid=memcache --init-groups memcached -d -S -l 127.0.0.1 -p 11211 -m 128
    rmq rabbitmq-server -detached
    for _ in $(seq 90); do rmq rabbitmqctl -q await_startup >/dev/null 2>&1 && break; sleep 2; done ;;
  stop-all)
    rmq rabbitmqctl -q stop >/dev/null 2>&1 || true
    pkill -x memcached || true
    REDISCLI_AUTH=$(sed -n 's/^requirepass //p' /etc/redis/icestore.conf) redis-cli -h 127.0.0.1 shutdown nosave >/dev/null 2>&1 || true
    pg "$PGBIN/pg_ctl" -D "$PGDATA" -w -m fast stop >/dev/null 2>&1 || true
    for _ in $(seq 30); do pgrep -x 'beam.smp|memcached|redis-server' >/dev/null || break; sleep 1; done ;;
  *) echo "unknown service $1"; exit 1 ;;
esac
