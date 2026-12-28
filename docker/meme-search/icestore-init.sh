#!/bin/bash
# IceStore start script for Meme Search. Runs as root, once per start:
#
#   - /data/secrets.env: SECRET_KEY_BASE (signs sessions) and the
#     database password, made on the first start.
#   - meme-search (the service name the image-to-text service calls back
#     on) is always allowed; MEME_SEARCH_ALLOWED_HOSTS adds yours.
#   - Every other blank variable is dropped, so the app uses its default.
#   - first start: initdb and the meme_search database and role.
#
# Then supervisord runs PostgreSQL and Meme Search (svc.sh).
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
DATABASE_URL="postgresql://meme_search:${DB_PASSWORD}@127.0.0.1:5432/meme_search"
export DB_PASSWORD DATABASE_URL

ensure_secret SECRET_KEY_BASE 64
SECRET_KEY_BASE=$(secret SECRET_KEY_BASE)
case "${MEME_SEARCH_ALLOWED_HOSTS:-}" in
  *"["*) log "MEME_SEARCH_ALLOWED_HOSTS still says [ZIMAOS-IP-ADDRESS]: set it to your ZimaOS IP address in the app settings"
         MEME_SEARCH_ALLOWED_HOSTS="" ;;
esac
MEME_SEARCH_ALLOWED_HOSTS="meme-search${MEME_SEARCH_ALLOWED_HOSTS:+,$MEME_SEARCH_ALLOWED_HOSTS}"
export SECRET_KEY_BASE MEME_SEARCH_ALLOWED_HOSTS
mkdir -p /rails/public/memes/direct-uploads
chown rails:rails /rails/public/memes /rails/public/memes/direct-uploads
# The embedding model is downloaded on the first start; keep it in /data.
mkdir -p "$DATA/cache"
chown rails:rails "$DATA/cache"
ln -sfn "$DATA/cache" /home/rails/.cache
HOME=/home/rails
export HOME

# ---- every other blank variable: the app's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022


# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE meme_search LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE meme_search OWNER meme_search;"
pg_psql -d meme_search -c "CREATE EXTENSION IF NOT EXISTS vector;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:8475"
cred_note "No sign-in: anyone who can reach this port can use Meme Search."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
