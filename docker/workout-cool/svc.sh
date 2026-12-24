#!/bin/bash
# Starts one Workout.cool service for supervisord. Usage: workout-cool-svc <name>
set -euo pipefail
svc=${1:?usage: workout-cool-svc <name>}

PGBIN=/usr/libexec/postgresql17

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[workout-cool] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the workoutcool role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE workoutcool PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    if [ "${SEED_SAMPLE_DATA:-}" = true ]; then
      /app/scripts/setup.sh true && touch /data/.seeded
      export SEED_SAMPLE_DATA=false
    fi
    exec /app/scripts/setup.sh pnpm start
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
