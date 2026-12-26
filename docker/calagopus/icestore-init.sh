#!/bin/bash
# IceStore start script for Calagopus Panel. Runs as root, once per start:
#
#   - /data/secrets.env: APP_ENCRYPTION_KEY and the database password, made
#     on first start. APP_ENCRYPTION_KEY set in the app settings wins.
#   - /var/lib/calagopus and /var/log/calagopus are kept in /data.
#   - Every other blank variable is dropped, so the panel uses its default.
#   - first start: initdb and the panel database and role.
#
# Then supervisord runs PostgreSQL and the panel (svc.sh). The panel's own
# setup page (first admin, panel address) opens on the first visit.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/panel" "$DATA/logs"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret APP_ENCRYPTION_KEY 32
ensure_secret DB_PASSWORD 24
[ -n "${APP_ENCRYPTION_KEY:-}" ] || APP_ENCRYPTION_KEY=$(secret APP_ENCRYPTION_KEY)
DB_PASSWORD=$(secret DB_PASSWORD)
export APP_ENCRYPTION_KEY DB_PASSWORD
export DATABASE_URL="postgresql://panel:${DB_PASSWORD}@127.0.0.1:5432/panel"
export DATABASE_MIGRATE=true PORT=8000 APP_LOG_DIRECTORY=/var/log/calagopus
[ -n "${APP_PRIMARY:-}" ] || export APP_PRIMARY=true
[ -n "${APP_ENABLE_WINGS_PROXY:-}" ] || export APP_ENABLE_WINGS_PROXY=true
[ -n "${APP_USE_DECRYPTION_CACHE:-}" ] || export APP_USE_DECRYPTION_CACHE=true

# ---- every other blank variable: the panel's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# The panel keeps its files in /var/lib/calagopus and logs in /var/log/calagopus.
for pair in /var/lib/calagopus:panel /var/log/calagopus:logs; do
  dir=${pair%%:*}
  if [ ! -L "$dir" ]; then
    rm -rf "$dir"
    ln -s "$DATA/${pair#*:}" "$dir"
  fi
done

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql18 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  PG_PASSWORD=$(openssl rand -hex 24) pg_initdb --data-checksums   # superuser; socket only
  pg_start_local
  pg_psql -c "CREATE ROLE panel LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE panel OWNER panel;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7483"
cred_note "Open it to run the setup: it makes the first admin account. Do this soon: until then, anyone who can open the page can."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
