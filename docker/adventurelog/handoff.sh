#!/bin/bash
# Runs as the command of upstream's entrypoint, after its migrations, admin
# setup and world data download. Stops the PostgreSQL icestore-init started
# for them and hands over to supervisord, which runs PostgreSQL again next to
# upstream's programs (nginx, gunicorn, frontend, memcached, worker).
set -euo pipefail
setpriv --reuid=postgres --regid=postgres --init-groups \
  /usr/lib/postgresql/16/bin/pg_ctl -D /data/postgres -m fast -w stop >/dev/null
exec supervisord -n -c /etc/icestore-supervisord.conf
