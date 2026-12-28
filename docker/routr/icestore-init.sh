#!/bin/bash
# IceStore start script for Routr. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, ROUTR_API_KEY (the Data API
#     key for rctl and the SDK) and the Cloak key that encrypts the stored
#     SIP passwords, made on the first start.
#   - /data/routr.yaml: written on every start from the settings below
#     (EXTERNAL_ADDRESS, SIP_LOCALNETS, LOG_LEVEL, SIP_TRACE), with SIP on
#     8499 (UDP and TCP), the Data API on 51907 and the health check on 8080.
#   - /data/certs: the TLS certificate the image makes for itself.
#   - first start: initdb and the routr database and role.
#
# Then supervisord runs PostgreSQL and Routr (svc.sh), which runs Routr's
# migrations before every start.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/certs"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
ensure_secret ROUTR_API_KEY 32
if ! grep -q '^CLOAK_KEY=' "$SECRETS"; then
  echo "CLOAK_KEY=k1.aesgcm256.$(openssl rand -base64 32 | tr '+/' '-_')" >> "$SECRETS"
fi
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
ROUTR_API_KEY=$(secret ROUTR_API_KEY)
CLOAK_KEY=$(secret CLOAK_KEY)
[ -n "$CLOAK_KEY" ] && [ -n "$ROUTR_API_KEY" ] || { log "could not make the keys"; exit 1; }
DATABASE_URL="postgresql://routr:${DB_PASSWORD}@127.0.0.1:5432/routr?schema=public"
export DB_PASSWORD DATABASE_URL ROUTR_API_KEY CLOAK_KEY
printf '%s' "$CLOAK_KEY" > "$DATA/certs/cloak.key"

# ---- routr.yaml ----
addr=${EXTERNAL_ADDRESS:-}
case $addr in
  ''|*ZIMAOS-IP-ADDRESS*)
    log "EXTERNAL_ADDRESS is not set: open the app settings and set it to your ZimaOS IP address."
    log "Until then Routr writes only its container address into calls, and phones on other machines can't reach it."
    addr="" ;;
esac
case ${LOG_LEVEL:-info} in debug|info|warn|error) level=${LOG_LEVEL:-info} ;; *) level=info ;; esac
case ${SIP_TRACE:-false} in true|1|yes) trace=true ;; *) trace=false ;; esac

{
  echo "apiVersion: v3"
  echo "kind: Routr"
  echo "ref: routr-one"
  echo "logLevel: $level"
  echo "spec:"
  echo "  edgeport:"
  if [ -n "$addr" ]; then
    echo "    externalAddrs:"
    echo "      - \"$addr\""
  fi
  if [ -n "${SIP_LOCALNETS:-}" ]; then
    echo "    localnets:"
    IFS=, read -ra nets <<< "$SIP_LOCALNETS"
    for n in "${nets[@]}"; do n=$(echo "$n" | tr -d ' '); [ -z "$n" ] || echo "      - \"$n\""; done
  fi
  echo "    ignoreLoopbackFromLocalnets: true"
  echo "    sipTrace: $trace"
  echo "    transport:"
  echo "      - protocol: udp"
  echo "        port: 8499"
  echo "      - protocol: tcp"
  echo "        port: 8499"
  echo "  data:"
  echo "    backend: postgres"
  echo "    url: secret://env/DATABASE_URL"
  echo "    encryptionKey: secret://file/data/certs/cloak.key"
  echo "    bindAddr: 0.0.0.0:51907"
  echo "    apiKeys:"
  echo "      - secret://env/ROUTR_API_KEY"
  echo "  dispatcher:"
  echo "    bindAddr: \"\""
  echo "  location:"
  echo "    bindAddr: \"\""
  echo "  connect:"
  echo "    bindAddr: \"\""
  echo "  health:"
  echo "    bindAddr: 0.0.0.0:8080"
} > "$DATA/routr.yaml"
chown -R routr:routr "$DATA/certs" "$DATA/routr.yaml"
chmod 600 "$DATA/routr.yaml" "$DATA/certs/cloak.key"
umask 022

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql16 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE routr LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE routr OWNER routr;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add DATA_API "<your ZimaOS IP>:8500"
cred_add API_KEY "${ROUTR_API_KEY}"
cred_add SIP "<your ZimaOS IP>:8499"
cred_note "On your computer: set ROUTR_API_KEY to this key and add --endpoint <your ZimaOS IP>:8500 --insecure to every rctl command. The key is saved in /DATA/AppData/routr/data/secrets.env."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
