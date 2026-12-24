#!/bin/bash
# IceStore start script for Invidious.
#
#   /data/postgres      PostgreSQL data
#   /data/secrets.env   database password, HMAC key and companion key
#
# Writes Invidious' config.yml and the companion's settings on every start,
# makes the database on the first start, then starts supervisord. Optional
# INVIDIOUS_* settings from the app settings are read by Invidious itself;
# blank ones are dropped so they keep their defaults.
set -euo pipefail
DATA=/data
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
SECRETS=$DATA/secrets.env
touch "$SECRETS"; chmod 600 "$SECRETS"
ensure_secret INVIDIOUS_DB_PASSWORD 16
ensure_secret INVIDIOUS_HMAC_KEY 20
ensure_secret COMPANION_KEY 8
DB_PASSWORD=$(secret INVIDIOUS_DB_PASSWORD)
HMAC_KEY=$(secret INVIDIOUS_HMAC_KEY)
COMPANION_KEY=$(secret COMPANION_KEY)

# Blank settings (ZimaOS passes them as empty strings) keep the defaults.
for name in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$name"
done

# ---- address: domain, port and https from PUBLIC_URL ----
PUBLIC_URL=${PUBLIC_URL:-http://localhost:7471}
PUBLIC_URL=${PUBLIC_URL%/}
proto=${PUBLIC_URL%%://*}
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}
host=${hostport%%:*}
if [ "$host" = "$hostport" ]; then
  if [ "$proto" = https ]; then port=443; else port=80; fi
else
  port=${hostport##*:}
fi
https_only=false; [ "$proto" = https ] && https_only=true
domain_lines=""
case $host in
  localhost|127.0.0.1) ;;
  *) domain_lines="domain: \"$host\"
external_port: $port" ;;
esac

# ---- Invidious config.yml, rewritten on every start ----
umask 022
cat > /invidious/config/config.yml <<EOC
# Written by the IceStore start script on every start. Change settings with
# INVIDIOUS_* variables in the app settings instead of editing this file.
db:
  user: kemal
  password: "$DB_PASSWORD"
  host: 127.0.0.1
  port: 5432
  dbname: invidious
check_tables: true
hmac_key: "$HMAC_KEY"
invidious_companion:
  - private_url: "http://127.0.0.1:8282/companion"
invidious_companion_key: "$COMPANION_KEY"
https_only: $https_only
$domain_lines
EOC
chown invidious:invidious /invidious/config/config.yml
chmod 640 /invidious/config/config.yml

# ---- companion settings ----
export SERVER_SECRET_KEY=$COMPANION_KEY HOST=127.0.0.1 PORT=8282 SERVER_BASE_PATH=/companion
mkdir -p /var/tmp/youtubei.js && chown companion:companion /var/tmp/youtubei.js

if [ "${AIO_DRY_RUN:-}" = 1 ]; then cat /invidious/config/config.yml; exit 0; fi

# ---- PostgreSQL: first start makes the database ----
chown -R postgres:postgres "$DATA/postgres"
chmod 700 "$DATA/postgres"
PGBIN=/usr/lib/postgresql/17/bin
if [ ! -s "$DATA/postgres/PG_VERSION" ]; then
  log "first start: creating the database"
  pwfile=$(mktemp); chmod 644 "$pwfile"; printf '%s\n' "$(openssl rand -hex 16)" > "$pwfile"
  gosu postgres "$PGBIN/initdb" -D "$DATA/postgres" -U postgres --pwfile="$pwfile" -E UTF8 --auth-local=peer --auth-host=scram-sha-256 >/dev/null
  rm -f "$pwfile"
  gosu postgres "$PGBIN/pg_ctl" -D "$DATA/postgres" -o "-c listen_addresses=''" -w start >/dev/null
  gosu postgres psql -v ON_ERROR_STOP=1 -q -v pw="$DB_PASSWORD" <<'SQL'
CREATE ROLE kemal LOGIN PASSWORD :'pw';
CREATE DATABASE invidious OWNER kemal;
SQL
  gosu postgres "$PGBIN/pg_ctl" -D "$DATA/postgres" -m fast -w stop >/dev/null
fi

# ---- CREDENTIALS banner ----
cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "No sign-in is needed to watch. To keep subscriptions, click Log in and register an account."

log "starting PostgreSQL, Invidious companion and Invidious"
exec supervisord -c /etc/supervisor/icestore.conf
