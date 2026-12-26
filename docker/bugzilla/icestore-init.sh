#!/bin/bash
# IceStore start script for Bugzilla. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and the admin's first
#     password, made on first start.
#   - MariaDB in /data/mysql with a bugs database and user.
#   - /data/bugzilla: Bugzilla's data/ folder (settings, attachments over
#     the size limit, graphs) and localconfig.
#   - upstream's checksetup.pl runs with an answers file on every start:
#     the first time it makes the tables and the admin (ADMIN_EMAIL), later
#     it applies upgrades. urlbase comes from PUBLIC_URL (Bugzilla builds
#     links and redirects from it); while it still has
#     [ZIMAOS-IP-ADDRESS], localhost is used and the log says so.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PORT=7534
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
APP=/var/www/html

mkdir -p "$DATA/mysql" "$DATA/bugzilla/data" /run/mysqld
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 16
ensure_secret ADMIN_PASSWORD 8
umask 022
DB_PASSWORD=$(secret DB_PASSWORD)
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
ADMIN_NAME=${ADMIN_NAME:-Admin}

PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:$PORT}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:$PORT. Bugzilla builds its links from it."
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
URLBASE="${PUBLIC_URL%/}/"

chown -R mysql:mysql "$DATA/mysql" /run/mysqld

# ---- MariaDB: database and user ----
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
fi
setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql" \
  --socket=/run/mysqld/mysqld.sock --bind-address=127.0.0.1 --port=3306 --skip-name-resolve \
  --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci >/dev/null 2>&1 &
for _ in $(seq 120); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS bugs CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'bugs'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'bugs'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT SELECT, INSERT, UPDATE, DELETE, INDEX, ALTER, CREATE, LOCK TABLES, CREATE TEMPORARY TABLES, DROP, REFERENCES ON bugs.* TO 'bugs'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL

# ---- checksetup.pl with an answers file ----
ANSWERS=$(mktemp)
chmod 600 "$ANSWERS"
q() { printf "'%s'" "$(printf '%s' "$1" | sed "s/[\\\\']/\\\\&/g")"; }
cat > "$ANSWERS" <<EOF2
\$answer{'ADMIN_EMAIL'}          = $(q "$ADMIN_EMAIL");
\$answer{'ADMIN_OK'}             = 'Y';
\$answer{'ADMIN_PASSWORD'}       = $(q "$ADMIN_PASSWORD");
\$answer{'ADMIN_REALNAME'}       = $(q "$ADMIN_NAME");
\$answer{'webservergroup'}       = 'www-data';
\$answer{'use_suexec'}           = '0';
\$answer{'db_driver'}            = 'mariadb';
\$answer{'db_host'}              = '127.0.0.1';
\$answer{'db_port'}              = 3306;
\$answer{'db_sock'}              = '';
\$answer{'db_name'}              = 'bugs';
\$answer{'db_user'}              = 'bugs';
\$answer{'db_pass'}              = '$DB_PASSWORD';
\$answer{'db_check'}             = 1;
\$answer{'create_htaccess'}      = 1;
\$answer{'index_html'}           = 0;
\$answer{'diffpath'}             = '/usr/bin';
\$answer{'interdiffbin'}         = '/usr/bin/interdiff';
\$answer{'webdotbase'}           = '/usr/bin/dot';
\$answer{'urlbase'}              = $(q "$URLBASE");
\$answer{'upgrade_notification'} = 'disabled';
\$answer{'db_mysql_ssl_ca_file'}     = '';
\$answer{'db_mysql_ssl_ca_path'}     = '';
\$answer{'db_mysql_ssl_client_cert'} = '';
\$answer{'db_mysql_ssl_client_key'}  = '';
EOF2
[ -s "$DATA/bugzilla/localconfig" ] || : > "$DATA/bugzilla/localconfig"
log "running checksetup.pl"
( cd "$APP" && perl checksetup.pl "$ANSWERS" ) > /tmp/checksetup.log 2>&1 || { tail -30 /tmp/checksetup.log; rm -f "$ANSWERS"; exit 1; }
rm -f "$ANSWERS"
tail -3 /tmp/checksetup.log
# urlbase is only taken from the answers file on first setup; keep it in step.
perl -I"$APP" -I"$APP/lib" -e '
  use Bugzilla; use Bugzilla::Config qw(:admin);
  my $p = Bugzilla->params; if ($p->{urlbase} ne $ARGV[0]) { SetParam("urlbase", $ARGV[0]); write_params(); print "[icestore] urlbase set to $ARGV[0]\n"; }
' "$URLBASE" 2>/dev/null || log "could not update urlbase"
chown -R www-data:www-data "$DATA/bugzilla/data"
mariadb-admin --socket=/run/mysqld/mysqld.sock -u root shutdown
wait

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add EMAIL "$ADMIN_EMAIL"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "This is the admin's first password, made for your install. Change it in Bugzilla under Preferences, Account."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/ &

exec "$@"
