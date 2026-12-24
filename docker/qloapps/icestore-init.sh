#!/bin/bash
# IceStore start script for QloApps.
#
#   /data/www            the shop files (copied from the image on the first start)
#   /data/mysql          MySQL's data
#   /data/secrets.env    the database password made for this install
#
# Starts MySQL (127.0.0.1 only) and Apache, prints the database details the
# web installer asks for, and once the installer has run, removes
# /data/www/install and renames /data/www/admin to a secret name.
set -euo pipefail
DATA=/data
WWW=$DATA/www
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA" "$DATA/mysql"
SECRETS=$DATA/secrets.env
touch "$SECRETS"; chmod 600 "$SECRETS"
ensure_secret QLOAPPS_DB_PASSWORD 16
ensure_secret MYSQL_ROOT_PASSWORD 16
DB_PASSWORD=$(secret QLOAPPS_DB_PASSWORD)
ROOT_PASSWORD=$(secret MYSQL_ROOT_PASSWORD)
DB_NAME=qloapps
DB_USER=qloapps

# ---- shop files ----
if [ ! -e "$WWW/index.php" ]; then
  log "first start: copying the QloApps files to /data/www"
  mkdir -p "$WWW"
  cp -a /opt/qloapps-dist/. "$WWW/"
fi
chown -R qloapps:qloapps "$WWW"

# ---- MySQL ----
chown -R mysql:mysql "$DATA/mysql"
mkdir -p /var/run/mysqld && chown mysql:mysql /var/run/mysqld
first_db=0
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the MySQL data folder"
  mysqld --initialize-insecure --user=mysql --datadir="$DATA/mysql" >/dev/null 2>&1
  first_db=1
fi
mysqld --user=mysql &
MYSQL_PID=$!
for _ in $(seq 1 120); do
  mysqladmin --protocol=socket -uroot ping --silent >/dev/null 2>&1 && break
  mysqladmin --protocol=socket -uroot -p"$ROOT_PASSWORD" ping --silent >/dev/null 2>&1 && break
  kill -0 "$MYSQL_PID" 2>/dev/null || { log "MySQL stopped while starting"; exit 1; }
  sleep 1
done
MYSQL=(mysql --protocol=socket -uroot)
"${MYSQL[@]}" -e "SELECT 1" >/dev/null 2>&1 || MYSQL=(mysql --protocol=socket -uroot -p"$ROOT_PASSWORD")
"${MYSQL[@]}" <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '${ROOT_PASSWORD}';
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` CHARACTER SET utf8mb4;
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED WITH mysql_native_password BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS '${DB_USER}'@'127.0.0.1' IDENTIFIED WITH mysql_native_password BY '${DB_PASSWORD}';
ALTER USER '${DB_USER}'@'localhost' IDENTIFIED WITH mysql_native_password BY '${DB_PASSWORD}';
ALTER USER '${DB_USER}'@'127.0.0.1' IDENTIFIED WITH mysql_native_password BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'localhost';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL
MYSQL=(mysql --protocol=socket -uroot -p"$ROOT_PASSWORD")
[ "$first_db" = 1 ] && log "first start: database $DB_NAME and user $DB_USER are ready"

# ---- after the web installer ----
installed=0
if [ -s "$WWW/config/settings.inc.php" ]; then
  installed=1
  if [ -d "$WWW/install" ]; then
    log "QloApps is installed: removing the install folder"
    rm -rf "$WWW/install"
  fi
  if [ -d "$WWW/admin" ]; then
    new="admin$(head -c 4 /dev/urandom | od -An -tu4 | tr -d ' \n' | cut -c1-6)"
    log "QloApps is installed: renaming the admin folder to $new"
    mv "$WWW/admin" "$WWW/$new"
  fi
fi
admin_dir=""
for d in "$WWW"/admin*/; do
  [ -f "${d}ajax-tab.php" ] && admin_dir=$(basename "$d") && break
done

url=http://localhost:7469
cred_reset
cred_add URL "$(cred_url "$url")"
if [ "$installed" = 1 ]; then
  [ -n "$admin_dir" ] && cred_add ADMIN "$(cred_url "$url/$admin_dir")"
  cred_note "Sign in to the admin page with the email and password you picked in the installer."
else
  cred_add "DATABASE SERVER" "127.0.0.1"
  cred_add "DATABASE NAME" "$DB_NAME"
  cred_add "DATABASE LOGIN" "$DB_USER"
  cred_add "DATABASE PASSWORD" "$DB_PASSWORD"
  cred_note "Open the URL and follow the installer. Type these database details on its database step."
  cred_note "When the installer is done, restart QloApps: the admin address is then shown here."
fi
/usr/local/lib/icestore/credentials.sh http://127.0.0.1/ &

# ---- Apache in the foreground; stop MySQL cleanly with it ----
stop() {
  log "stopping"
  apache2ctl -k graceful-stop >/dev/null 2>&1 || true
  mysqladmin --protocol=socket -uroot -p"$ROOT_PASSWORD" shutdown >/dev/null 2>&1 || kill "$MYSQL_PID" 2>/dev/null || true
  wait "$MYSQL_PID" 2>/dev/null || true
  exit 0
}
trap stop TERM INT
log "starting Apache on port 80"
apache2ctl -D FOREGROUND &
APACHE_PID=$!
wait -n "$APACHE_PID" "$MYSQL_PID" || true
log "Apache or MySQL stopped; stopping the container so it restarts"
stop
