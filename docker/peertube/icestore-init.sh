#!/bin/bash
# IceStore start script for PeerTube. Runs as root, once per start:
#
#   - PUBLIC_URL -> PEERTUBE_WEBSERVER_HOSTNAME / _PORT / _HTTPS. While it
#     still holds [ZIMAOS-IP-ADDRESS], a help page runs instead of PeerTube
#     (PeerTube writes its address into the database on first start).
#   - /db/secrets.env: PeerTube's secret and the database password, made on
#     first start. PEERTUBE_SECRET from the app settings wins.
#   - the root password: PT_INITIAL_ROOT_PASSWORD from the app settings, else
#     /db/.root_password, made on first start. PeerTube only reads it when
#     it creates the root account on its very first start.
#   - first start: initdb, the peertube role and database, pg_trgm/unaccent.
#
# Then supervisord runs PostgreSQL, Redis and PeerTube (svc.sh).
set -euo pipefail

DB=/db
SECRETS=$DB/secrets.env
PASS_FILE=$DB/.root_password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

# ---- blank settings mean "PeerTube's default" ----
# ZimaOS passes empty strings for settings left empty; node-config would
# read some of them (JSON ones fail to parse).
for v in $(compgen -e); do
  case $v in
    PEERTUBE_*|PT_INITIAL_ROOT_PASSWORD|HTTP_PROXY|HTTPS_PROXY)
      [ -n "${!v}" ] || unset "$v" ;;
  esac
done

# ---- PUBLIC_URL ----
PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7338}
PUBLIC_URL=${PUBLIC_URL%/}
export PUBLIC_URL
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*|*localhost*|*127.0.0.1*)
    [ -z "${AIO_DRY_RUN:-}" ] || { log "dry run: PUBLIC_URL is a placeholder"; exit 0; }
    exec setpriv --reuid=peertube --regid=peertube --init-groups \
      node /usr/local/lib/icestore/guard.mjs ;;
esac
if [[ $PUBLIC_URL =~ ^(https?)://([^/:]+)(:([0-9]+))?$ ]]; then
  scheme=${BASH_REMATCH[1]}
  PEERTUBE_WEBSERVER_HOSTNAME=${BASH_REMATCH[2]}
  if [ -n "${BASH_REMATCH[4]}" ]; then
    PEERTUBE_WEBSERVER_PORT=${BASH_REMATCH[4]}
  elif [ "$scheme" = https ]; then
    PEERTUBE_WEBSERVER_PORT=443
  else
    PEERTUBE_WEBSERVER_PORT=80
  fi
  if [ "$scheme" = https ]; then PEERTUBE_WEBSERVER_HTTPS=true; else PEERTUBE_WEBSERVER_HTTPS=false; fi
  export PEERTUBE_WEBSERVER_HOSTNAME PEERTUBE_WEBSERVER_PORT PEERTUBE_WEBSERVER_HTTPS
else
  log "PUBLIC_URL '$PUBLIC_URL' is not like http://192.168.1.10:7338 or https://video.example.com (no path); fix it in the app settings"
  exit 1
fi

# Live streams: the RTMP port inside is the one published, so the address
# PeerTube shows streamers is right.
export PEERTUBE_LIVE_RTMP_PORT=${PEERTUBE_LIVE_RTMP_PORT:-7339}
export PEERTUBE_ADMIN_EMAIL=${PEERTUBE_ADMIN_EMAIL:-admin@example.com}

mkdir -p "$DB/postgres" "$DB/redis" /data /config
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret PEERTUBE_SECRET 32
ensure_secret DB_PASS 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if [ -n "${PEERTUBE_SECRET:-}" ]; then
  log "using PEERTUBE_SECRET from the app settings"
else
  PEERTUBE_SECRET=$(secret PEERTUBE_SECRET)
fi
PEERTUBE_DB_PASSWORD=$(secret DB_PASS)
export PEERTUBE_SECRET PEERTUBE_DB_PASSWORD

# ---- root password ----
PASSWORD_SET=
if [ -n "${PT_INITIAL_ROOT_PASSWORD:-}" ]; then
  PASSWORD_SET=1
elif [ -s "$PASS_FILE" ]; then
  PT_INITIAL_ROOT_PASSWORD=$(cat "$PASS_FILE")
else
  openssl rand -hex 12 > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  PT_INITIAL_ROOT_PASSWORD=$(cat "$PASS_FILE")
  log "first start: made the root password in /db/.root_password."
fi
export PT_INITIAL_ROOT_PASSWORD
umask 022

# PeerTube runs as peertube (upstream's user); ZimaOS makes the folders as root.
find /data /config ! -user peertube -exec chown peertube:peertube {} + 2>/dev/null || true
chown redis:redis "$DB/redis"
chmod 700 "$DB/redis"

# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/17/bin "$DB/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE peertube LOGIN PASSWORD '${PEERTUBE_DB_PASSWORD}';" \
          -c "CREATE DATABASE peertube OWNER peertube;"
  pg_psql -d peertube -c "CREATE EXTENSION IF NOT EXISTS pg_trgm;" \
          -c "CREATE EXTENSION IF NOT EXISTS unaccent;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$PUBLIC_URL"
cred_add USERNAME root
cred_add PASSWORD "$PT_INITIAL_ROOT_PASSWORD"
[ -n "$PASSWORD_SET" ] || cred_note "Also saved in /DATA/AppData/peertube/db/.root_password"
cred_note "Only used when the root account is made on the first start. Change it in My settings after you sign in."

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
