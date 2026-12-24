#!/bin/bash
# IceStore start script for LedgerSMB. Runs as root on every start:
#
#   - /data/secrets.env: the password of lsmb_dbadmin, the role you sign in
#     to setup.pl with (it may create companies and users), made on the first start.
#   - first start: initdb in /data/postgres and the lsmb_dbadmin role.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DBADMIN_PASSWORD 16
[ -n "${DBADMIN_PASSWORD:-}" ] || DBADMIN_PASSWORD=$(secret DBADMIN_PASSWORD)
[ -n "$DBADMIN_PASSWORD" ] || { log "could not make DBADMIN_PASSWORD"; exit 1; }
export DBADMIN_PASSWORD

# ---- app settings ----
export POSTGRES_HOST=127.0.0.1 POSTGRES_PORT=5432

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE lsmb_dbadmin LOGIN CREATEDB CREATEROLE PASSWORD '${DBADMIN_PASSWORD}';"
  pg_stop_local
fi
ln -sfn "$(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1)" /usr/local/lib/icestore/pgbin

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7782")"
cred_add "SETUP PAGE" "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7782/setup.pl")"
cred_add "DATABASE ADMIN USER" "lsmb_dbadmin"
cred_add "DATABASE ADMIN PASSWORD" "$DBADMIN_PASSWORD"
cred_note "Sign in to setup.pl with these, create your company and your first user, then sign in at /login.pl."

/usr/local/lib/icestore/credentials.sh http://127.0.0.1:80/login.pl &
# Hosts without IPv6: nginx stops on its "listen [::]:80" lines, so drop them.
if [ ! -e /proc/net/if_inet6 ]; then
  sed -i '/listen \[::\]/d' /etc/nginx/nginx.conf /etc/nginx/sites-available/default 2>/dev/null || true
fi

exec /init
