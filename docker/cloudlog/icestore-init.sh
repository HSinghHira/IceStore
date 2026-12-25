#!/bin/bash
# Cloudlog start script for IceStore. It does upstream's script.sh job and the
# MariaDB image's first-start job, with per-install secrets:
#   - /data/state/secrets.env keeps the database password, the encryption key
#     and the first user's password (made once).
#   - First start: a new MariaDB in /data/mariadb gets the cloudlog database
#     and user, upstream's install.sql, and the demo user m0abc (upstream's
#     password is "demo") gets this install's own password instead.
#   - Every start: application/config/config.php and database.php are written
#     from upstream's templates. base_url follows the address in the browser.
#   - Uploads, backups, QSL cards and downloaded data live in /data.
set -eu
DATA=/data
STATE=$DATA/state
SECRETS=$STATE/secrets.env
WEB=/var/www/html
. /usr/local/lib/icestore/lib.sh
export LOG_TAG=icestore

mkdir -p "$STATE" "$DATA/mariadb" /run/mysqld
(umask 077; touch "$SECRETS")
ensure_secret DB_PASSWORD 16
ensure_secret ENCRYPTION_KEY 16
ensure_secret ADMIN_PASSWORD 8
DB_PASSWORD=$(secret DB_PASSWORD)
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)

# Folders Cloudlog writes to, kept in /data (filled from the release once).
for d in uploads backup updates assets/qslcard assets/json images/eqsl_card_images; do
  keep="$DATA/files/$d"
  mkdir -p "$keep"
  if [ -z "$(ls -A "$keep" 2>/dev/null)" ]; then cp -a "/opt/cloudlog/defaults/$d/." "$keep/"; fi
  if [ ! -L "$WEB/$d" ]; then rm -rf "${WEB:?}/$d"; ln -s "$keep" "$WEB/$d"; fi
done
mkdir -p "$DATA/logs"
if [ ! -L "$WEB/application/logs" ]; then rm -rf "$WEB/application/logs"; ln -s "$DATA/logs" "$WEB/application/logs"; fi
chown -R www-data:www-data "$DATA/files" "$DATA/logs"

# Config, from upstream's templates (script.sh), every start.
T=/opt/cloudlog/install/config
sed -e "s|%DATABASE%|cloudlog|g; s|%USERNAME%|cloudlog|g; s|%PASSWORD%|${DB_PASSWORD}|g; s|%HOSTNAME%|127.0.0.1|g" \
  "$T/database.php" > "$WEB/application/config/database.php"
sed -e "s|%baselocator%|${BASE_LOCATOR:-IO91WM}|g; s|%directory%|/var/www/html|g; s|%encryption_key%|$(secret ENCRYPTION_KEY)|g" \
    -e "s|^\$config\['base_url'\].*|\$config['base_url'] = ((!empty(\$_SERVER['HTTPS']) \&\& \$_SERVER['HTTPS'] !== 'off') \|\| (\$_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '') === 'https' ? 'https' : 'http') . '://' . (\$_SERVER['HTTP_HOST'] ?? 'localhost') . '/';|" \
  "$T/config.php" > "$WEB/application/config/config.php"
grep -q "HTTP_HOST" "$WEB/application/config/config.php" || { log "could not set base_url"; exit 1; }
chown root:www-data "$WEB/application/config/config.php" "$WEB/application/config/database.php"
chmod 640 "$WEB/application/config/config.php" "$WEB/application/config/database.php"

# MariaDB, first start only.
chown -R mysql:mysql "$DATA/mariadb" /run/mysqld
if [ ! -d "$DATA/mariadb/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mariadb" --auth-root-authentication-method=socket >/dev/null
  setpriv --reuid=mysql --regid=mysql --init-groups /usr/sbin/mariadbd --datadir="$DATA/mariadb" \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  for _ in $(seq 1 60); do
    mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
    sleep 1
  done
  mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE cloudlog CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER 'cloudlog'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER 'cloudlog'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL ON cloudlog.* TO 'cloudlog'@'localhost';
GRANT ALL ON cloudlog.* TO 'cloudlog'@'127.0.0.1';
SQL
  mariadb --socket=/run/mysqld/mysqld.sock cloudlog < /opt/cloudlog/install/assets/install.sql
  hash=$(ADMIN_PASSWORD="$ADMIN_PASSWORD" php -r 'echo password_hash(getenv("ADMIN_PASSWORD"), PASSWORD_DEFAULT);')
  mariadb --socket=/run/mysqld/mysqld.sock cloudlog -e "UPDATE users SET user_password='${hash}' WHERE user_name='m0abc';"
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait
fi

cred_reset
cred_add "User" "m0abc"
cred_add "Password" "$ADMIN_PASSWORD"
cred_note "Change the user name, callsign and password under Admin > User Accounts."

# Apache reopens /dev/stderr; let www-data write to the log Docker gave root.
chown www-data "/proc/$$/fd/1" "/proc/$$/fd/2"
exec /usr/bin/supervisord -n -c /etc/supervisor/cloudlog.conf
