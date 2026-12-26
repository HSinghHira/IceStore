#!/bin/sh
# IceStore: start PostgreSQL and Redis before upstream's migrations
# (50-laravel-automations.sh). s6 takes them over afterwards (s6/postgres,
# s6/redis).
set -e
PGBIN=/usr/lib/postgresql/17/bin
mkdir -p /run/postgresql && chown postgres:postgres /run/postgresql
setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_ctl" -D /data/postgres \
  -o "-c listen_addresses=127.0.0.1 -c port=5432 -c unix_socket_directories=/run/postgresql" -w start >/dev/null
setpriv --reuid=redis --regid=redis --init-groups redis-server --bind 127.0.0.1 --port 6379 \
  --dir /data/redis --appendonly yes --save "" --daemonize yes
