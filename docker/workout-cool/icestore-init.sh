#!/bin/bash
# IceStore start script for Workout.cool. Runs as root on every start:
#
#   - /data/secrets.env: BETTER_AUTH_SECRET and the database password,
#     made on the first start. A value set in the app settings wins.
#   - The exercise library is imported on the first start only (marker
#     /data/.seeded); upstream's setup script runs the migrations every start.
#   - Every blank variable is dropped, so Workout.cool uses its default.
#   - First start: initdb, then the workoutcool database and role.
#
# Then supervisord runs PostgreSQL and Workout.cool (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
ensure_secret BETTER_AUTH_SECRET 32
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

export DATABASE_URL="postgresql://workoutcool:${DB_PASSWORD}@127.0.0.1:5432/workoutcool"
export BETTER_AUTH_SECRET="${BETTER_AUTH_SECRET:-$(secret BETTER_AUTH_SECRET)}"
export BETTER_AUTH_URL="${BETTER_AUTH_URL:-http://localhost:7740}"
export DEFAULT_BILLING_MODE="${DEFAULT_BILLING_MODE:-DISABLED}"
export NODE_ENV=production PORT=3000
if [ -f "$DATA/.seeded" ]; then export SEED_SAMPLE_DATA=false; else export SEED_SAMPLE_DATA=true; fi

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022



# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE workoutcool LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE workoutcool OWNER workoutcool;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_note "Open Workout.cool and sign up to make your account."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
