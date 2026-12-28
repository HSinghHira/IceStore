#!/bin/bash
# IceStore start script for Colanode. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on the first start.
#   - /data/config.json: the server's settings, written on every start from
#     COLANODE_NAME, COLANODE_VERIFICATION, MAX_FILE_SIZE and the SMTP_*
#     variables. Files go to /data/storage.
#   - first start: initdb and the colanode database and role (pgvector).
#
# Then supervisord runs PostgreSQL, Valkey, the server and nginx (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/storage" "$DATA/valkey"
umask 077
touch "$SECRETS"

ensure_secret DB_PASSWORD 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD
export POSTGRES_URL="postgres://colanode:${DB_PASSWORD}@127.0.0.1:5432/colanode"
export REDIS_URL="redis://127.0.0.1:6379/0"

# ---- config.json ----
case ${COLANODE_VERIFICATION:-automatic} in automatic|manual|email) verify=${COLANODE_VERIFICATION:-automatic} ;; *) verify=automatic ;; esac
email='{"enabled":false}'
if [ -n "${SMTP_HOST:-}" ]; then
  email=$(jq -nc --arg h "$SMTP_HOST" --arg p "${SMTP_PORT:-587}" --arg u "${SMTP_USER:-}" \
    --arg w "${SMTP_PASSWORD:-}" --arg f "${SMTP_FROM:-colanode@example.com}" --arg s "${SMTP_SECURE:-false}" \
    '{enabled:true, from:{email:$f, name:"Colanode"},
      provider:{type:"smtp", host:$h, port:($p|tonumber), secure:($s=="true"), auth:{user:$u, password:$w}}}')
elif [ "$verify" = email ]; then
  log "COLANODE_VERIFICATION=email needs SMTP_HOST; using automatic"
  verify=automatic
fi
jq -n --arg name "${COLANODE_NAME:-Colanode}" --arg verify "$verify" --argjson email "$email" \
  --arg size "${MAX_FILE_SIZE:-524288000}" '{
  name: $name,
  mode: "standalone",
  cors: {origin: true, maxAge: 7200},
  account: {verificationType: $verify, otpTimeout: 600, google: {enabled: false}},
  postgres: {url: "env://POSTGRES_URL"},
  redis: {url: "env://REDIS_URL", db: 0, eventsChannel: "events"},
  storage: {tus: {locker: {type: "redis", prefix: "colanode:tus:lock"}, cache: {type: "none"}},
            provider: {type: "file", directory: "/data/storage"}},
  email: $email,
  workspace: {maxFileSize: $size}
}' > "$DATA/config.json"
chown node:node "$DATA/config.json" "$DATA/storage"
chown -R node:node "$DATA/storage"
umask 022

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql18 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE colanode LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE colanode OWNER colanode;"
  pg_psql -d colanode -c "CREATE EXTENSION IF NOT EXISTS vector;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add SERVER "http://<your ZimaOS IP>:8503"
cred_add WEB_APP "http://<your ZimaOS IP>:8504"
cred_note "Add the SERVER address in the Colanode desktop app, then create your account there. The web app (WEB_APP) works only behind https. With COLANODE_VERIFICATION=automatic anyone who can reach the server can sign up."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
