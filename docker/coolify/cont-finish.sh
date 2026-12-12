#!/bin/sh
# s6 runs this (as www-data) when the container stops, after Coolify's own
# services are down: stop Docker (and the apps in it), PostgreSQL and Redis
# cleanly before s6 exits and the rest is killed.
pidfile=/run/icestore/supervisord.pid
[ -s "$pidfile" ] || exit 0
pid=$(cat "$pidfile")
echo "[icestore] stopping Docker, PostgreSQL and Redis..."
supervisorctl -c /etc/supervisor/icestore.conf shutdown >/dev/null 2>&1 || exit 0
i=0
while [ -d "/proc/$pid" ] && [ "$i" -lt 75 ]; do
  sleep 1
  i=$((i + 1))
done
echo "[icestore] stopped."
