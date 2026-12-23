#!/bin/bash
# Starts one GlitchTip service for supervisord. Usage: glitchtip-svc <db|app>
set -euo pipefail
svc=${1:?usage: glitchtip-svc <db|app>}
PGBIN=/usr/lib/postgresql/17/bin
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

case $svc in
  db)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    deadline=$((SECONDS + 600))
    until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[app] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE glitchtip PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /code
    as_app() { setpriv --reuid=app --regid=app --init-groups "$@"; }
    # Upstream's start runs init_database (migrations) itself; run it here
    # first so the admin account can be made before the server starts.
    as_app python manage.py init_database
    as_app python manage.py shell -c "
import os
from django.contrib.auth import get_user_model
U = get_user_model()
email = os.environ['ADMIN_EMAIL']
u = U.objects.filter(email=email).first()
if u is None:
    U.objects.create_superuser(email=email, password=os.environ['ADMIN_PASSWORD'])
    print('[app] created the admin account', email)
" || echo "[app] could not create the admin account (continuing)"
    export SKIP_INIT=true
    exec setpriv --reuid=app --regid=app --init-groups ./bin/start.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
