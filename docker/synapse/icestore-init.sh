#!/bin/bash
# IceStore start script for Synapse. Runs as root, then hands over to
# upstream's /start.py (which runs Synapse as user 991).
#
#   - SYNAPSE_SERVER_NAME must be set (your domain, or your ZimaOS IP and
#     port). It is part of every user and room ID and can never change, so
#     nothing starts while it still has [ZIMAOS-IP-ADDRESS].
#   - First start: `/start.py generate` writes /data/homeserver.yaml with
#     this install's secrets and SQLite. Later starts use that file as is:
#     edit it with the Files app to change settings.
#   - /data/icestore/secrets.env: the admin password. A background job makes
#     the admin account (SYNAPSE_ADMIN_USER, default admin) once Synapse
#     answers, and remembers that it did.
#   - Every blank variable is dropped, so the default is used.
set -euo pipefail

DATA=${ICESTORE_DATA:-/data/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

name=${SYNAPSE_SERVER_NAME:-}
case $name in
  ""|*ZIMAOS-IP-ADDRESS*)
    log "SYNAPSE_SERVER_NAME is not set. In the app settings, set it to your domain (like matrix.example.com) or to your ZimaOS IP and port (like 192.168.1.20:7194). It can never change later. Waiting..."
    [ -n "${AIO_DRY_RUN:-}" ] && exit 0
    sleep 300
    exit 1 ;;
  http://*|https://*)
    log "SYNAPSE_SERVER_NAME is a name, not an address: leave out http:// or https://"
    [ -n "${AIO_DRY_RUN:-}" ] && exit 0
    sleep 60
    exit 1 ;;
esac

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
ensure_secret ADMIN_PASSWORD 12
admin=${SYNAPSE_ADMIN_USER:-admin}
PASSWORD_SET=
if [ -n "${SYNAPSE_ADMIN_PASSWORD:-}" ]; then PASSWORD_SET=1; pass=$SYNAPSE_ADMIN_PASSWORD; else pass=$(secret ADMIN_PASSWORD); fi
unset SYNAPSE_ADMIN_PASSWORD
[ -n "$pass" ] || { log "could not make the admin password"; exit 1; }
export SYNAPSE_REPORT_STATS=${SYNAPSE_REPORT_STATS:-no}

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: server_name=$name admin=$admin pass_len=${#pass}"
  exit 0
fi

CONFIG=/data/homeserver.yaml
if [ ! -f "$CONFIG" ]; then
  log "first start: writing homeserver.yaml for $name"
  chown 991:991 /data
  /start.py generate
fi
# Synapse (user 991) owns its data; the made password stays root-only.
find /data -mindepth 1 -maxdepth 1 ! -name icestore ! -user 991 -exec chown -R 991:991 {} +

# Makes the admin account once Synapse answers, then remembers it did.
make_admin() {
  local i
  [ -f "$DATA/admin-made" ] && return 0
  for i in $(seq 120); do
    sleep 5
    curl -fsS -o /dev/null http://127.0.0.1:8008/health 2>/dev/null || continue
    if register_new_matrix_user -c "$CONFIG" -u "$admin" -p "$pass" -a http://127.0.0.1:8008 >/dev/null 2>&1; then
      touch "$DATA/admin-made"
      log "made the admin account @$admin:$name"
    else
      log "could not make @$admin:$name (it may already exist); touch icestore/admin-made to stop trying"
    fi
    return 0
  done
}
make_admin &

cred_reset
cred_add HOMESERVER "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7194")"
cred_add USER "@$admin:$name"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in SYNAPSE_ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$pass"
  cred_note "Also saved in /DATA/AppData/synapse/data/icestore/secrets.env"
fi
cred_note "Sign in with a Matrix app (like Element). Sign-up is off: add people with the admin API or homeserver.yaml."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8008/health" &

exec "$@"
