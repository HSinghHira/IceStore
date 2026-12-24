#!/bin/bash
# IceStore start script for Plausible Analytics. Runs as root on every start:
#
#   - /var/lib/plausible/secrets.env: database password and SECRET_KEY_BASE,
#     made on the first start.
#   - postgres/ and clickhouse/ in the same folder hold the two databases.
#   - BASE_URL with [ZIMAOS-IP-ADDRESS] still in it: localhost is used and the
#     log says what to set.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/var/lib/plausible
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret SECRET_KEY_BASE 64
ensure_secret DB_PASSWORD 24
[ -n "${SECRET_KEY_BASE:-}" ] || SECRET_KEY_BASE=$(secret SECRET_KEY_BASE)
[ -n "$SECRET_KEY_BASE" ] || { log "could not make SECRET_KEY_BASE"; exit 1; }
export SECRET_KEY_BASE
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD

# ---- app settings ----
BASE_URL=${BASE_URL:-http://[ZIMAOS-IP-ADDRESS]:7787}
case $BASE_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "BASE_URL is still $BASE_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7787. Until then Plausible only works at http://localhost:7787."
    BASE_URL=${BASE_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export BASE_URL SECRET_KEY_BASE=$(secret SECRET_KEY_BASE)
export DATABASE_URL="postgres://plausible:${DB_PASSWORD}@127.0.0.1:5432/plausible"
export CLICKHOUSE_DATABASE_URL="http://127.0.0.1:8123/plausible_events_db"
export TMPDIR=/var/lib/plausible/tmp HTTP_PORT=8000 LISTEN_IP=0.0.0.0 LOG_LEVEL=${LOG_LEVEL:-warning}

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p "$DATA/clickhouse" "$DATA/tmp"
chown 999 "$DATA" "$DATA/tmp"
chown -R clickhouse:clickhouse "$DATA/clickhouse"
# ClickHouse keeps its data, access lists and caches under /var/lib/clickhouse
rm -rf /var/lib/clickhouse
ln -sfn "$DATA/clickhouse" /var/lib/clickhouse
chown 999 "/proc/$$/fd/1" "/proc/$$/fd/2"

# ---- PostgreSQL ----
mkdir -p "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/libexec/postgresql16 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE plausible LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE plausible OWNER plausible;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7787")"
cred_note "Open the address above and make your account. The first account is the owner."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
