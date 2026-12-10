#!/bin/sh
# Found before /usr/bin/supervisord on PATH, so upstream's init.sh ends here.
# Stops the MariaDB that icestore-init started for the migrations, then
# starts the real supervisord, which runs MariaDB again (icestore.conf).
if [ -S /run/mysqld/mysqld.sock ]; then
  echo "[icestore] stopping the start-up MariaDB; supervisord takes over"
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown || true
  i=0
  while [ -S /run/mysqld/mysqld.sock ] && [ "$i" -lt 60 ]; do sleep 1; i=$((i + 1)); done
fi
exec /usr/bin/supervisord "$@"
