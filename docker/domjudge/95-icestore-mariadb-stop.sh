#!/bin/bash
# IceStore: stop the setup copy of MariaDB; supervisord starts it next.
set -eu
# The mariadb client reads MYSQL_HOST and MYSQL_PORT (set for DOMjudge);
# these calls go over the socket.
unset MYSQL_HOST MYSQL_PORT
mariadb-admin --socket=/run/mysqld/mysqld.sock -uroot -p"${MYSQL_ROOT_PASSWORD}" shutdown
for _ in $(seq 1 30); do
  [ -S /run/mysqld/mysqld.sock ] || break
  sleep 1
done
echo "[icestore] MariaDB setup copy stopped"
