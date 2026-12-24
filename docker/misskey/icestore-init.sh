#!/bin/bash
# IceStore start script for Misskey. Runs as root on every start:
#
#   - /icestore/secrets.env: the database password, made on the first start.
#   - /misskey/.config/default.yml: written on every start from PUBLIC_URL.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD

# ---- app settings ----
PUBLIC_URL=${PUBLIC_URL:-http://localhost:7793}
PUBLIC_URL=${PUBLIC_URL%/}/
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7793, in the app settings." ;;
esac
mkdir -p /misskey/.config
cat > /misskey/.config/default.yml <<YML
url: '${PUBLIC_URL}'
port: 3000
db:
  host: 127.0.0.1
  port: 5432
  db: misskey
  user: misskey
  pass: '${DB_PASSWORD}'
dbReplications: false
redis:
  host: 127.0.0.1
  port: 6379
fulltextSearch:
  provider: sqlLike
id: 'aidx'
proxyBypassHosts:
  - api.deepl.com
  - api-free.deepl.com
  - www.recaptcha.net
  - hcaptcha.com
  - challenges.cloudflare.com
YML

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p "$DATA/redis" /misskey/files
chown redis:redis "$DATA/redis"
chown -R 991:991 /misskey/files /misskey/.config

# ---- PostgreSQL ----
mkdir -p "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE misskey LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE misskey OWNER misskey;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7793")"
cred_note "Open the address right away and make the first account; it becomes the admin."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
