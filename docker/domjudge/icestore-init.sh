#!/bin/bash
# IceStore start script for DOMjudge (domserver).
#   - /data/secrets.env: MYSQL_PASSWORD and MYSQL_ROOT_PASSWORD, made on the
#     first start. MariaDB listens on 127.0.0.1 only.
#   - /data/mysql: the MariaDB data; /data/etc: DOMjudge's own secrets.
#   - Then upstream's /scripts/start.sh runs its setup (first start: the
#     database and the admin password) and supervisord.
set -eu
DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/etc" "$DATA/mysql" "$DATA/judgehost"
umask 077
touch "$SECRETS"
ensure_secret MYSQL_PASSWORD 24
ensure_secret MYSQL_ROOT_PASSWORD 24
MYSQL_PASSWORD=$(secret MYSQL_PASSWORD)
MYSQL_ROOT_PASSWORD=$(secret MYSQL_ROOT_PASSWORD)
umask 022
MYSQL_HOST=127.0.0.1
MYSQL_PORT=3306
MYSQL_USER=domjudge
MYSQL_DATABASE=domjudge
export MYSQL_PASSWORD MYSQL_ROOT_PASSWORD MYSQL_HOST MYSQL_PORT MYSQL_USER MYSQL_DATABASE
chown -R mysql:mysql "$DATA/mysql"
chmod 755 "$DATA/judgehost"

cred_reset
cred_add URL "http://<your ZimaOS IP>:8483"
cred_add USER admin
cred_note "The admin password is in /DATA/AppData/domjudge/data/etc/initial_admin_password.secret (open it with the Files app)."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:80/public &

exec "$@"
