#!/bin/bash
# IceStore start script for ZenTao. Runs as root on every start, then
# hands over to upstream's entrypoint (s6):
#
#   - turns on the image's built-in MariaDB (MYSQL_INTERNAL=true); its data
#     is in /data/mysql, ZenTao's files in /data/zentao.
#   - /data/secrets.env: a database root password made on first start.
#     The image ships its database with root's password set to 123456;
#     before the image starts, the database is started once on its own to
#     set this install's password and drop the image's anonymous accounts.
#     ZenTao gets the same password (MYSQL_PASSWORD), which the install
#     wizard fills in for you.
#   - blank variables are dropped, so ZenTao uses its defaults.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 16
umask 022
DB_PASSWORD=$(secret DB_PASSWORD)
export MYSQL_INTERNAL=true MYSQL_HOST=127.0.0.1 MYSQL_PORT=3306 MYSQL_USER=root MYSQL_PASSWORD=$DB_PASSWORD
[ -n "${PROTOCOL_TYPE:-}" ] || export PROTOCOL_TYPE=http

# ---- once: this install's database password ----
# Same steps as the image's own MariaDB service (s6-available/mysql/run):
# the shipped data, the rendered my.cnf, then mysqld_safe, started here
# just long enough to change the password before anything else uses it.
MARK=$DATA/mysql/.icestore-password-set
if [ ! -e "$MARK" ]; then
  ZB=/opt/zbox/run/mysql
  SOCK=/data/mysql/tmp/mysql.sock
  sq() { "$ZB/mysql" -uroot -p"$1" -S "$SOCK" "${@:2}"; }
  mkdir -p /data/mysql/data /data/mysql/etc /data/mysql/logs /data/mysql/tmp
  [ -d /data/mysql/data/mysql ] || cp -rp /opt/zbox/data/mysql/* /data/mysql/data/
  [ -f /data/mysql/etc/my.cnf ] || ( . /etc/s6/s6-init/envs; /usr/bin/render-template /opt/zbox/etc/mysql/my.cnf.tpl > /data/mysql/etc/my.cnf )
  chown -R nobody:nogroup /data/mysql
  rm -f /data/mysql/tmp/mysqld.pid
  "$ZB/mysqld_safe" --defaults-file=/data/mysql/etc/my.cnf --datadir=/data/mysql/data \
    --pid-file=/data/mysql/tmp/mysqld.pid >/dev/null 2>&1 &
  for _ in $(seq 120); do
    sq 123456 -e "SELECT 1" >/dev/null 2>&1 && break
    sq "$DB_PASSWORD" -e "SELECT 1" >/dev/null 2>&1 && break
    sleep 1
  done
  if sq 123456 -e "SELECT 1" >/dev/null 2>&1; then
    sq 123456 -N -e "SELECT CONCAT('DROP USER IF EXISTS ''''@''', host, ''';') FROM mysql.user WHERE user=''" | sq 123456
    sq 123456 -N -e "SELECT CONCAT('ALTER USER ''root''@''', host, ''' IDENTIFIED BY ''$DB_PASSWORD'';') FROM mysql.user WHERE user='root'" | sq 123456
    sq "$DB_PASSWORD" -e "FLUSH PRIVILEGES"
    log "set this install's database password (it replaced the image's shipped one)"
  fi
  sq "$DB_PASSWORD" -e "SELECT 1" >/dev/null 2>&1 && touch "$MARK"
  "$ZB/mysqladmin" -uroot -p"$DB_PASSWORD" -S "$SOCK" shutdown >/dev/null 2>&1 || true
  wait || true
  rm -f /data/mysql/tmp/mysqld.pid
fi

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

exec /usr/bin/entrypoint.sh "$@"
