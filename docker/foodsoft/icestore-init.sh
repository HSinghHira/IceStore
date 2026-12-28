#!/bin/bash
# IceStore start script for Foodsoft.
#   - /data/secrets.env: SECRET_KEY_BASE, the database password and
#     ADMIN_PASSWORD (the first password of the admin user), made on the
#     first start. SECRET_KEY_BASE set in the app settings wins.
#   - First start: MariaDB data folder, the foodsoft database and user,
#     then rake db:setup (schema and upstream's minimal seed data) and the
#     admin password set to ADMIN_PASSWORD instead of the seed's "secret".
#   - /data/mysql and /data/redis; uploaded files in /usr/src/app/storage
#     (upstream's volume).
set -eu
DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql" "$DATA/redis" /usr/src/app/storage /run/mysqld
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASSWORD 9
grep -q '^SECRET_KEY_BASE=' "$SECRETS" || echo "SECRET_KEY_BASE=$(openssl rand -hex 64)" >> "$SECRETS"
umask 022
DB_PASSWORD=$(secret DB_PASSWORD)
ADMIN_PASSWORD="Ice-$(secret ADMIN_PASSWORD)"
[ -n "${SECRET_KEY_BASE:-}" ] || SECRET_KEY_BASE=$(secret SECRET_KEY_BASE)
DATABASE_URL="mysql2://foodsoft:${DB_PASSWORD}@127.0.0.1:3306/foodsoft?encoding=utf8mb4"
REDIS_URL=redis://127.0.0.1:6379
# Upstream forces https unless told not to; ZimaOS serves plain http.
[ -n "${RAILS_FORCE_SSL:-}" ] || RAILS_FORCE_SSL=false
export SECRET_KEY_BASE DATABASE_URL REDIS_URL RAILS_FORCE_SSL

chown -R mysql:mysql "$DATA/mysql" /run/mysqld
chown -R redis:redis "$DATA/redis"
chown -R nobody:nogroup /usr/src/app/storage

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ---- MariaDB (a setup copy; supervisord runs it afterwards) ----
first=0
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: making the MariaDB data folder"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
  first=1
fi
mariadbd --user=mysql --datadir="$DATA/mysql" --bind-address=127.0.0.1 --port=3306 \
  --socket=/run/mysqld/mysqld.sock --skip-name-resolve >/tmp/mariadb-setup.log 2>&1 &
for _ in $(seq 1 60); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock -uroot ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb --socket=/run/mysqld/mysqld.sock -uroot <<SQL
CREATE DATABASE IF NOT EXISTS foodsoft CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'foodsoft'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'foodsoft'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON foodsoft.* TO 'foodsoft'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL
cd /usr/src/app
if [ "$first" = 1 ]; then
  log "first start: creating the tables and the admin user"
  setpriv --reuid=nobody --regid=nogroup --clear-groups ./docker-entrypoint.sh bundle exec rake db:schema:load db:seed
  ADMIN_PASSWORD="$ADMIN_PASSWORD" setpriv --reuid=nobody --regid=nogroup --clear-groups ./docker-entrypoint.sh \
    bundle exec rails runner 'u = User.find_by(nick: "admin"); u.password = ENV.fetch("ADMIN_PASSWORD"); u.set_password; u.save!(validate: false)'
else
  setpriv --reuid=nobody --regid=nogroup --clear-groups ./docker-entrypoint.sh bundle exec rake db:migrate
fi
mariadb-admin --socket=/run/mysqld/mysqld.sock -uroot shutdown
for _ in $(seq 1 30); do [ -S /run/mysqld/mysqld.sock ] || break; sleep 1; done

cred_reset
cred_add URL "http://<your ZimaOS IP>:8486"
cred_add USER admin
cred_add PASSWORD "${ADMIN_PASSWORD}"
cred_note "Also saved in /DATA/AppData/foodsoft/data/secrets.env (ADMIN_PASSWORD). Change it after you sign in."

exec "$@"
