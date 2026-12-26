#!/bin/bash
# Starts one Frappe Helpdesk service for supervisord. Usage: helpdesk-svc <name>
# The bench services run as upstream's frappe user, with the commands
# pwd.yml gives them. Upstream's entrypoint (it links the built assets into
# sites/) runs once in icestore-init instead of in each service, where the
# four copies raced each other.
set -uo pipefail
BENCH=/home/frappe/frappe-bench
# exec can run a command but not a shell function, so this is a list.
AS_FRAPPE=(setpriv --reuid=frappe --regid=0 --clear-groups env HOME=/home/frappe)
wait_db() {
  for _ in $(seq 120); do
    mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && redis-cli -h 127.0.0.1 ping >/dev/null 2>&1 && return
    sleep 1
  done
}
cd "$BENCH"
case ${1:?} in
  mariadb)
    exec setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults \
      --datadir=/data/mysql --socket=/run/mysqld/mysqld.sock --bind-address=127.0.0.1 --port=3306 \
      --skip-name-resolve --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci \
      --skip-character-set-client-handshake --innodb-snapshot-isolation=OFF ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server --bind 127.0.0.1 --port 6379 \
      --dir /data/redis --appendonly yes --save "" ;;
  backend)
    wait_db; exec "${AS_FRAPPE[@]}" start.sh ;;
  websocket)
    wait_db; exec "${AS_FRAPPE[@]}" /home/frappe/.nvm/current/bin/node "$BENCH/apps/frappe/socketio.js" ;;
  worker)
    wait_db; exec "${AS_FRAPPE[@]}" bench worker --queue long,default,short ;;
  scheduler)
    wait_db; exec "${AS_FRAPPE[@]}" bench schedule ;;
  nginx)
    export BACKEND=127.0.0.1:8000 SOCKETIO=127.0.0.1:9000 FRAPPE_SITE_NAME_HEADER=frontend
    # nginx's logs are links to /dev/stdout and /dev/stderr, which belong to
    # root under supervisord; hand them to frappe first.
    chown frappe "/proc/$$/fd/1" "/proc/$$/fd/2"
    exec "${AS_FRAPPE[@]}" /usr/local/bin/nginx-entrypoint.sh ;;
  *) echo "unknown service $1"; exit 1 ;;
esac
