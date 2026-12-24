#!/bin/bash
# IceStore start script for ZoneMinder: make the database on the first
# start, keep go2rtc's WebRTC port on the published number, print the
# CREDENTIALS box, then hand over to s6-overlay (upstream's /init).
set -euo pipefail

CONF=${AIO_CONFIG:-/config}
SECRETS=$CONF/icestore/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$CONF/icestore" "$CONF/mysql"
touch "$SECRETS"
chmod 600 "$SECRETS"
ensure_secret ZM_DB_PASSWORD 16
DB_PASS=$(secret ZM_DB_PASSWORD)
# Upstream's init scripts read the password from ZM_DB_PASS_FILE.
PASS_FILE=${ZM_DB_PASS_FILE:-$CONF/icestore/db-password}
(umask 077; printf '%s' "$DB_PASS" > "$PASS_FILE")
unset ZM_DB_PASS

# First start: an empty MariaDB with the zm database and its user.
chown -R mysql:mysql "$CONF/mysql"
if [ ! -d "$CONF/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$CONF/mysql" --auth-root-authentication-method=socket \
    --skip-test-db > /dev/null
  mkdir -p /run/mysqld
  chown mysql:mysql /run/mysqld
  setpriv --reuid=mysql --regid=mysql --init-groups /usr/sbin/mariadbd --datadir="$CONF/mysql" \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  for _ in $(seq 60); do
    mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
    sleep 1
  done
  mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE IF NOT EXISTS zm;
CREATE USER IF NOT EXISTS 'zmuser'@'localhost' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON zm.* TO 'zmuser'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready (ZoneMinder loads its tables next)"
fi

# go2rtc tells browsers which WebRTC port to use, so it must be the same
# number inside and outside: 7674. Upstream writes this file only when it is
# missing, so ours is used.
if [ ! -f "$CONF/go2rtc.yaml" ]; then
  cat > "$CONF/go2rtc.yaml" <<'YAML'
# go2rtc config (written by IceStore). ZoneMinder adds camera streams through
# the API at runtime. Browsers reach the API through Apache at /zm/go2rtc/.
# WebRTC listens on 7674 because that is the port published by the app.
# Docs: https://github.com/AlexxIT/go2rtc#configuration
api:
  listen: "127.0.0.1:1984"
rtsp:
  listen: ":8554"
webrtc:
  listen: ":7674"
YAML
  chown 33:33 "$CONF/go2rtc.yaml" 2>/dev/null || true
fi

# ZoneMinder has no login until you turn it on (Options, System, OPT_USE_AUTH).
cred_reset
cred_add URL "http://<your ZimaOS IP>:7673/zm/"
cred_note "ZoneMinder starts without a login. Turn it on under Options, System, OPT_USE_AUTH; the first user is admin with the password admin, change it right away."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1/zm/ &

exec /init "$@"
