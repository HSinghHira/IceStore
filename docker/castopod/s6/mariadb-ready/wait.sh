#!/bin/sh
# Waits until MariaDB answers, so Castopod's migrations find the database.
i=0
until mariadb-admin --no-defaults --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
  i=$((i + 1))
  [ "$i" -le 120 ] || { echo "[icestore] MariaDB did not start"; exit 1; }
  sleep 1
done
