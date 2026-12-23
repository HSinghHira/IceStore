#!/bin/sh
# IceStore start script for Pastefy: per-install DB password, MariaDB in
# /data/mysql, then Pastefy. If either process stops, the container stops.
set -eu

DATA=/data
mkdir -p "$DATA/mysql" /run/mysqld
chown -R mysql:mysql "$DATA/mysql" /run/mysqld

if [ ! -s "$DATA/secrets.env" ]; then
  echo "DB_PASS=$(openssl rand -hex 24)" > "$DATA/secrets.env"
  chmod 600 "$DATA/secrets.env"
  echo "[icestore] first start: made the database password"
fi
. "$DATA/secrets.env"

NEW=0
if [ ! -d "$DATA/mysql/mysql" ]; then
  NEW=1
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
fi

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  echo "[icestore] dry run: database folder and password ready, stopping"
  exit 0
fi

mariadbd --user=mysql --datadir="$DATA/mysql" --socket=/run/mysqld/mysqld.sock \
  --bind-address=127.0.0.1 --port=3306 --skip-name-resolve &
DBPID=$!

i=0
until mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
  i=$((i+1)); [ $i -gt 60 ] && { echo "[icestore] MariaDB did not start"; exit 1; }
  sleep 1
done

# Runs every start, so a lost grant or a changed password is put right.
mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE IF NOT EXISTS pastefy CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'pastefy'@'127.0.0.1' IDENTIFIED BY '$DB_PASS';
CREATE USER IF NOT EXISTS 'pastefy'@'localhost' IDENTIFIED BY '$DB_PASS';
ALTER USER 'pastefy'@'127.0.0.1' IDENTIFIED BY '$DB_PASS';
ALTER USER 'pastefy'@'localhost' IDENTIFIED BY '$DB_PASS';
GRANT ALL ON pastefy.* TO 'pastefy'@'127.0.0.1';
GRANT ALL ON pastefy.* TO 'pastefy'@'localhost';
FLUSH PRIVILEGES;
SQL
[ "$NEW" = 1 ] && echo "[icestore] database created"

export DATABASE_PASSWORD="$DB_PASS"
# SERVER_NAME is used for raw and share links. Until the IP is filled in,
# fall back to localhost so Pastefy still starts.
SERVER_NAME=${SERVER_NAME:-http://localhost:7432}
case $SERVER_NAME in
  *ZIMAOS-IP-ADDRESS*)
    echo "[icestore] SERVER_NAME still says [ZIMAOS-IP-ADDRESS]; using http://localhost:7432 until you set your ZimaOS IP address."
    SERVER_NAME=http://localhost:7432 ;;
esac
export SERVER_NAME

"$@" &
APPPID=$!
trap 'kill $APPPID 2>/dev/null; mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown 2>/dev/null; exit 0' TERM INT

while kill -0 $APPPID 2>/dev/null && kill -0 $DBPID 2>/dev/null; do sleep 2; done
echo "[icestore] a process stopped, stopping the container"
kill $APPPID 2>/dev/null || true
mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown 2>/dev/null || true
exit 1
