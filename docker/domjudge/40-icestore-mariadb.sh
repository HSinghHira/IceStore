#!/bin/bash
# IceStore: start MariaDB for upstream's setup script (50-domjudge.sh). On
# the first start, make the data folder, the root password, the domjudge
# database and its user. 95-icestore-mariadb-stop.sh stops this copy; then
# supervisord runs MariaDB (conf.d/mariadb.conf).
set -eu
# The mariadb client reads MYSQL_HOST and MYSQL_PORT (set for DOMjudge);
# these calls go over the socket.
unset MYSQL_HOST MYSQL_PORT
DATADIR=/data/mysql
first=0
if [ ! -d "$DATADIR/mysql" ]; then
  echo "[icestore] first start: making the MariaDB data folder"
  mariadb-install-db --user=mysql --datadir="$DATADIR" --skip-test-db >/dev/null
  first=1
fi
mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld
mariadbd --user=mysql --datadir="$DATADIR" --bind-address=127.0.0.1 --port=3306 \
  --socket=/run/mysqld/mysqld.sock --skip-name-resolve --max-connections=1000 --max-allowed-packet=512M --innodb-log-file-size=256M >/tmp/mariadb-setup.log 2>&1 &
for _ in $(seq 1 60); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
if [ "$first" = 1 ]; then
  mariadb --socket=/run/mysqld/mysqld.sock -uroot <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
CREATE USER 'root'@'127.0.0.1' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'127.0.0.1' WITH GRANT OPTION;
CREATE DATABASE IF NOT EXISTS domjudge CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'domjudge'@'127.0.0.1' IDENTIFIED BY '${MYSQL_PASSWORD}';
CREATE USER 'domjudge'@'localhost' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON domjudge.* TO 'domjudge'@'127.0.0.1';
GRANT ALL PRIVILEGES ON domjudge.* TO 'domjudge'@'localhost';
FLUSH PRIVILEGES;
SQL
else
  # Keep the users' passwords the same as /data/secrets.env.
  mariadb --socket=/run/mysqld/mysqld.sock -uroot -p"${MYSQL_ROOT_PASSWORD}" <<SQL
ALTER USER 'domjudge'@'127.0.0.1' IDENTIFIED BY '${MYSQL_PASSWORD}';
ALTER USER 'domjudge'@'localhost' IDENTIFIED BY '${MYSQL_PASSWORD}';
SQL
fi
echo "[icestore] MariaDB is up for setup"
