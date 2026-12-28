#!/bin/sh
# IceStore start script for PgDog. Runs once per start, as root.
#
#   PGDOG_ADMIN_PASSWORD comes from the app settings, else from
#   /data/.icestore-secrets.env (made on the first start); it signs in to
#   PgDog's admin database (psql -U admin admin). /data/pgdog.toml and
#   /data/users.toml are written once from PGDOG_SERVER_HOST and friends; edit
#   them in the data folder for more databases, sharding or pool settings.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/data/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$(dirname "$SECRETS")"
umask 077
touch "$SECRETS"

# rnd BYTES: random hex. Read from /dev/urandom, so no openssl is needed.
rnd() { head -c "$1" /dev/urandom | od -An -tx1 | tr -d ' \n'; }

# keep NAME BYTES: the value set in the app settings wins; blank means the one
# saved in $SECRETS, made on the first start. Exports NAME.
keep() {
  eval "_v=\${$1:-}"
  if [ -z "$_v" ]; then
    if ! grep -q "^$1=" "$SECRETS"; then
      echo "$1=$(rnd "$2")" >> "$SECRETS"
      log "first start: made $1 (saved in the data folder)"
    fi
    _v=$(secret "$1")
  fi
  eval "$1=\$_v"
  export "$1"
}
umask 022
keep PGDOG_ADMIN_PASSWORD 16
while [ ! -s /data/pgdog.toml ] && [ -z "${PGDOG_SERVER_HOST:-}" ]; do
  log "waiting: set PGDOG_SERVER_HOST, PGDOG_DATABASE, PGDOG_USER and PGDOG_PASSWORD in the app settings (or put pgdog.toml and users.toml in the data folder)"
  sleep 60
done
if [ ! -s /data/pgdog.toml ]; then
  log "first start: writing /data/pgdog.toml and /data/users.toml"
  cat > /data/pgdog.toml <<TOML
# Written by IceStore on the first start; edit freely (see docs.pgdog.dev).
[general]
host = "0.0.0.0"
port = 6432
openmetrics_port = 9090

[admin]
password = "${PGDOG_ADMIN_PASSWORD}"

[[databases]]
name = "${PGDOG_DATABASE}"
host = "${PGDOG_SERVER_HOST}"
port = ${PGDOG_SERVER_PORT:-5432}
database_name = "${PGDOG_DATABASE}"
TOML
  cat > /data/users.toml <<TOML
[[users]]
name = "${PGDOG_USER}"
database = "${PGDOG_DATABASE}"
password = "${PGDOG_PASSWORD}"
TOML
  chmod 600 /data/users.toml
fi
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add POSTGRES "postgres://<user>:<password>@<your ZimaOS IP>:8480/<database>"
cred_add ADMIN "psql -h <your ZimaOS IP> -p 8480 -U admin admin"
cred_note "Also saved in /DATA/AppData/pgdog/data/.icestore-secrets.env (PGDOG_ADMIN_PASSWORD)"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:9090/metrics &

exec "$@"
