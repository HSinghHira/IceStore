#!/bin/bash
# MariaDB and Redis for Pterodactyl, run by supervisord. icestore-init
# starts both in the background for the migrations and upstream's cache
# step; "handoff" (upstream entrypoint's command) stops them and starts
# supervisord, which runs them from then on.
set -uo pipefail
case ${1:?} in
  handoff)
    shift
    redis-cli -h 127.0.0.1 shutdown >/dev/null 2>&1 || true
    mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown >/dev/null 2>&1 || true
    for _ in $(seq 60); do
      pgrep -x mariadbd >/dev/null || pgrep -x redis-server >/dev/null || break
      sleep 1
    done
    exec "$@"
    ;;
  mariadb)
    if mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; then
      mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
    fi
    exec su-exec mysql mariadbd --no-defaults --datadir=/data/mysql --socket=/run/mysqld/mysqld.sock \
      --bind-address=127.0.0.1 --port=3306 --skip-name-resolve
    ;;
  redis)
    redis-cli -h 127.0.0.1 shutdown >/dev/null 2>&1 && sleep 1
    exec su-exec redis redis-server --bind 127.0.0.1 --port 6379 --dir /data/redis --appendonly yes --save ""
    ;;
esac
