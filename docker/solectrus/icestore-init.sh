#!/bin/bash
# IceStore start script for SOLECTRUS. Runs as root, once per start:
#
#   - /data/secrets.env: SECRET_KEY_BASE, ADMIN_PASSWORD (signs in to the
#     dashboard's settings), the database password, and the InfluxDB
#     admin password and token, made on the first start.
#   - /data/influxdb: InfluxDB 2 with the org and bucket "solectrus"; your
#     collectors write there with the token (port 8086 in the container).
#   - Every other blank variable is dropped, so the app uses its default.
#   - first start: initdb and the solectrus database and role.
#
# Then supervisord runs PostgreSQL, Redis, InfluxDB and SOLECTRUS (svc.sh).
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
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
DATABASE_URL="postgresql://solectrus:${DB_PASSWORD}@127.0.0.1:5432/solectrus_production"
export DB_PASSWORD DATABASE_URL

ensure_secret SECRET_KEY_BASE 64
ensure_secret ADMIN_PASSWORD 9
ensure_secret INFLUX_ADMIN_PASSWORD 18
ensure_secret INFLUX_TOKEN 32
[ -n "${SECRET_KEY_BASE:-}" ] || SECRET_KEY_BASE=$(secret SECRET_KEY_BASE)
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD="Ice-$(secret ADMIN_PASSWORD)"
INFLUX_TOKEN=$(secret INFLUX_TOKEN)
INFLUX_ADMIN_PASSWORD=$(secret INFLUX_ADMIN_PASSWORD)
DB_HOST=127.0.0.1
DB_USER=solectrus
REDIS_URL=redis://127.0.0.1:6379/1
INFLUX_HOST=127.0.0.1
INFLUX_PORT=8086
: "${INFLUX_ORG:=solectrus}"
: "${INFLUX_BUCKET:=solectrus}"
export SECRET_KEY_BASE ADMIN_PASSWORD INFLUX_TOKEN DB_HOST DB_USER REDIS_URL INFLUX_HOST INFLUX_PORT INFLUX_ORG INFLUX_BUCKET
mkdir -p /data/influxdb
chown -R app:app /data/influxdb
if [ ! -f /data/influxdb/influxd.bolt ]; then
  log "first start: setting up InfluxDB"
  setpriv --reuid=app --regid=app --init-groups influxd --bolt-path /data/influxdb/influxd.bolt \
    --engine-path /data/influxdb/engine --http-bind-address 127.0.0.1:8086 --reporting-disabled >/tmp/influx-setup.log 2>&1 &
  ipid=$!
  for _ in $(seq 1 60); do curl -fsS -o /dev/null http://127.0.0.1:8086/health && break; sleep 1; done
  influx setup --host http://127.0.0.1:8086 --username admin --password "$INFLUX_ADMIN_PASSWORD" \
    --org "$INFLUX_ORG" --bucket "$INFLUX_BUCKET" --token "$INFLUX_TOKEN" --force >/dev/null
  kill "$ipid"; wait "$ipid" 2>/dev/null || true
fi

# ---- every other blank variable: the app's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022


# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE solectrus LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE solectrus_production OWNER solectrus;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:8497"
cred_add ADMIN_PASSWORD "${ADMIN_PASSWORD}"
cred_add INFLUX_TOKEN "${INFLUX_TOKEN}"
cred_note "Collectors write to InfluxDB at http://<your ZimaOS IP>:8498 with org ${INFLUX_ORG}, bucket ${INFLUX_BUCKET} and this token. Both are saved in /DATA/AppData/solectrus/data/secrets.env (ADMIN_PASSWORD with Ice- in front)."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
