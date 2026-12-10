#!/bin/bash
# my_init's main command. Runs after icestore-prep.sh and once runit has
# started MariaDB, Redis and nginx:
#   - every blank variable is dropped, so Seafile uses its default (ZimaOS
#     passes settings left empty as empty strings);
#   - PUBLIC_URL becomes SEAFILE_SERVER_PROTOCOL and SEAFILE_SERVER_HOSTNAME
#     (Seahub builds its links and the upload/download address from them on
#     every start, so changing PUBLIC_URL later works);
#   - the database root and seafile users get this install's passwords;
#   - the CREDENTIALS banner, then upstream's /scripts/enterpoint.sh, which
#     sets Seafile up on first start and runs it.
set -euo pipefail

DATA=${AIO_DATA:-/shared}
SECRETS=$DATA/state/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7154}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings"
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
proto=${PUBLIC_URL%%://*}
rest=${PUBLIC_URL#*://}
hostport=${rest%%/*}
log "Seafile works at $proto://$hostport (open it at exactly that address)"

ROOT_PW=$(secret MYSQL_ROOT_PASSWORD)
DB_PW=$(secret DB_PASSWORD)
export SEAFILE_SERVER_PROTOCOL=$proto SEAFILE_SERVER_HOSTNAME=$hostport SITE_ROOT=/
export CSRF_TRUSTED_ORIGINS="[\"$proto://$hostport\"]"
export JWT_PRIVATE_KEY=$(secret JWT_PRIVATE_KEY)
export SEAFILE_AI_SECRET_KEY=$JWT_PRIVATE_KEY
export SEAFILE_MYSQL_DB_HOST=127.0.0.1 SEAFILE_MYSQL_DB_PORT=3306 SEAFILE_MYSQL_DB_USER=seafile
export SEAFILE_MYSQL_DB_PASSWORD=$DB_PW INIT_SEAFILE_MYSQL_ROOT_PASSWORD=$ROOT_PW
export SEAFILE_MYSQL_DB_CCNET_DB_NAME=ccnet_db SEAFILE_MYSQL_DB_SEAFILE_DB_NAME=seafile_db SEAFILE_MYSQL_DB_SEAHUB_DB_NAME=seahub_db
export CACHE_PROVIDER=redis REDIS_HOST=127.0.0.1 REDIS_PORT=6379 REDIS_PASSWORD=$(secret REDIS_PASSWORD)
export TIME_ZONE=${TIME_ZONE:-${TZ:-Etc/UTC}}
export INIT_SEAFILE_ADMIN_EMAIL=${INIT_SEAFILE_ADMIN_EMAIL:-admin@example.com}
export INIT_SEAFILE_ADMIN_PASSWORD=${INIT_SEAFILE_ADMIN_PASSWORD:-$(secret ADMIN_PASSWORD)}
export NON_ROOT=false ENABLE_GO_FILESERVER=${ENABLE_GO_FILESERVER:-true}
export SEAFILE_LOG_TO_STDOUT=${SEAFILE_LOG_TO_STDOUT:-true}
export ENABLE_SEADOC=${ENABLE_SEADOC:-false} ENABLE_NOTIFICATION_SERVER=${ENABLE_NOTIFICATION_SERVER:-false}
export ENABLE_SEAFILE_AI=${ENABLE_SEAFILE_AI:-false} ENABLE_FACE_RECOGNITION=${ENABLE_FACE_RECOGNITION:-false}
[ "$ENABLE_SEADOC" = true ] && export SEADOC_SERVER_URL=${SEADOC_SERVER_URL:-$proto://$hostport/sdoc-server}

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "$proto://$hostport")"
cred_add EMAIL "$INIT_SEAFILE_ADMIN_EMAIL"
if [ "$INIT_SEAFILE_ADMIN_PASSWORD" = "$(secret ADMIN_PASSWORD)" ]; then
  cred_add PASSWORD "$INIT_SEAFILE_ADMIN_PASSWORD"
else
  cred_add PASSWORD "(the INIT_SEAFILE_ADMIN_PASSWORD you set)"
fi
cred_note "This admin is made on the very first start only. Change the password in Settings once you are in."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run (start) finished"
  exit 0
fi

# ---- MariaDB users (runit started the server) ----
sock=/run/mysqld/mysqld.sock
for _ in $(seq 1 90); do
  mariadb-admin --socket=$sock ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb --socket=$sock -uroot <<SQL
DROP USER IF EXISTS ''@'localhost';
CREATE USER IF NOT EXISTS 'root'@'127.0.0.1' IDENTIFIED BY '${ROOT_PW}';
ALTER USER 'root'@'127.0.0.1' IDENTIFIED BY '${ROOT_PW}';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'127.0.0.1' WITH GRANT OPTION;
ALTER USER IF EXISTS 'seafile'@'%' IDENTIFIED BY '${DB_PW}';
FLUSH PRIVILEGES;
SQL

/usr/local/lib/icestore/credentials.sh http://127.0.0.1/api2/ping/ &
exec /scripts/enterpoint.sh
