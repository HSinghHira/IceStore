#!/bin/bash
# IceStore start script for Moodle. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and ADMIN_PASSWORD (the
#     first password of the admin user), made on the first start.
#   - config.php is written on every start: MOODLE_URL is wwwroot, the
#     files folder (dataroot) is /data/moodledata.
#   - first start: admin/cli/install_database.php with that admin password.
#   - Every other blank variable is dropped, so the app uses its default.
#   - first start: initdb and the moodle database and role.
#
# Then supervisord runs PostgreSQL and Moodle (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
DATABASE_URL="postgresql://moodle:${DB_PASSWORD}@127.0.0.1:5432/moodle"
export DB_PASSWORD DATABASE_URL

ensure_secret ADMIN_PASSWORD 9
ADMIN_PASSWORD="Ice-$(secret ADMIN_PASSWORD)"
[ -n "${MOODLE_URL:-}" ] || MOODLE_URL=http://localhost
MOODLE_URL=${MOODLE_URL%/}
mkdir -p "$DATA/moodledata"
chown www-data:www-data "$DATA/moodledata"
cat > /var/www/html/config.php <<PHP
<?php  // Written by the IceStore start script on every start.
unset(\$CFG);
global \$CFG;
\$CFG = new stdClass();
\$CFG->dbtype    = 'pgsql';
\$CFG->dblibrary = 'native';
\$CFG->dbhost    = '';
\$CFG->dbname    = 'moodle';
\$CFG->dbuser    = 'moodle';
\$CFG->dbpass    = '${DB_PASSWORD}';
\$CFG->prefix    = 'mdl_';
\$CFG->dboptions = array('dbsocket' => '/run/postgresql', 'dbport' => 5432);
\$CFG->wwwroot   = '${MOODLE_URL}';
\$CFG->dataroot  = '$DATA/moodledata';
\$CFG->admin     = 'admin';
\$CFG->directorypermissions = 02777;
\$CFG->routerconfigured = false;
\$CFG->sslproxy  = ${MOODLE_SSLPROXY:-false};
require_once('/var/www/html/lib/setup.php');
PHP
chown root:www-data /var/www/html/config.php
chmod 640 /var/www/html/config.php
export ADMIN_PASSWORD MOODLE_URL

# ---- every other blank variable: the app's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022


# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE moodle LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE moodle OWNER moodle;"
  log "first start: installing Moodle (a few minutes)"
  setpriv --reuid=www-data --regid=www-data --init-groups php /var/www/html/admin/cli/install_database.php \
    --agree-license --adminuser=admin --adminpass="$ADMIN_PASSWORD" \
    --adminemail="${MOODLE_ADMIN_EMAIL:-admin@example.com}" \
    --fullname="${MOODLE_SITE_NAME:-Moodle}" --shortname="${MOODLE_SITE_NAME:-Moodle}"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$MOODLE_URL"
cred_add User admin
cred_add Password "$ADMIN_PASSWORD"

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
