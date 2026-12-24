#!/bin/sh
# Waits until the built-in PostgreSQL takes connections, then runs "$@"
# (upstream's API or worker command). Gives up after 10 minutes, so
# supervisord restarts it.
i=0
until setpriv --reuid=postgres --regid=postgres --init-groups /usr/lib/postgresql/14/bin/pg_isready -q -h 127.0.0.1 -p 5432; do
  i=$((i + 1))
  [ "$i" -lt 300 ] || { echo "[icestore] gave up waiting for PostgreSQL"; exit 1; }
  sleep 2
done
[ $# -eq 0 ] || exec "$@"
