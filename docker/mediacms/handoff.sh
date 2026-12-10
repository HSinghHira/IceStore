#!/bin/bash
# Runs as the command of upstream's entrypoint (after it has copied the
# settings and fixed file owners): starts PostgreSQL and Redis for a while,
# runs upstream's prestart.sh (migrations, the first admin, static files,
# nginx and supervisord programs), stops them again and hands over to
# upstream's supervisord, which then runs PostgreSQL and Redis too.
set -e
cd /home/mediacms.io/mediacms
/usr/local/bin/mediacms-svc start
. deploy/docker/prestart.sh
/usr/local/bin/mediacms-svc stop
echo "[icestore] starting MediaCMS (PostgreSQL, Redis, web, nginx and workers)"
exec /usr/bin/supervisord -c /etc/supervisor/supervisord.conf
