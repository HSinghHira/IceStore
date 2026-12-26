#!/bin/bash
# IceStore start script for Bagisto. Runs as root on every start, then
# hands over to upstream's entrypoint (which starts supervisord):
#
#   - /data/mysql, /data/storage and /data/.env: the image's installed
#     database, storage folder (uploads, logs) and settings, copied in on
#     first start. The image links its database and storage paths to
#     them; .env is copied into the app on every start.
#   - /data/secrets.env: made on first start. The image ships the same
#     APP_KEY, database passwords and admin password (admin@example.com /
#     admin123) to everyone; before anything else uses the database, it is
#     started once on its own to set this install's passwords, and .env
#     gets a new APP_KEY. The admin password is in the CREDENTIALS box.
#   - PUBLIC_URL becomes APP_URL (links in emails, live admin
#     notifications). Blank variables are dropped.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 16
ensure_secret DB_ROOT_PASSWORD 16
ensure_secret ADMIN_PASSWORD 8
umask 022
DB_PASSWORD=$(secret DB_PASSWORD)
DB_ROOT_PASSWORD=$(secret DB_ROOT_PASSWORD)
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ---- first start: copy the image's install into /data ----
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: copying the installed store into $DATA"
  mkdir -p "$DATA/mysql"
  cp -a /opt/icestore/mysql/. "$DATA/mysql/"
fi
chown -R mysql:mysql "$DATA/mysql"
if [ ! -d "$DATA/storage/app" ]; then
  mkdir -p "$DATA/storage"
  cp -a /opt/icestore/storage/. "$DATA/storage/"
fi
chown -R www-data:www-data "$DATA/storage"
if [ ! -s "$DATA/.env" ]; then
  cp /opt/icestore/env "$DATA/.env"
  sed -i "s|^APP_KEY=.*|APP_KEY=base64:$(openssl rand -base64 32)|" "$DATA/.env"
fi
chown www-data:www-data "$DATA/.env"
install -o www-data -g www-data -m 644 "$DATA/.env" /var/www/bagisto/.env

# ---- once: this install's passwords ----
MARK=$DATA/mysql/.icestore-passwords-set
if [ ! -e "$MARK" ]; then
  mkdir -p /run/mysqld && chown mysql:mysql /run/mysqld
  /usr/sbin/mysqld --user=mysql --datadir=/var/lib/mysql --skip-networking >/dev/null 2>&1 &
  for _ in $(seq 120); do
    mysqladmin ping --silent >/dev/null 2>&1 && break
    sleep 1
  done
  HASH=$(ADMIN_PASSWORD="$ADMIN_PASSWORD" php -r 'echo password_hash(getenv("ADMIN_PASSWORD"), PASSWORD_BCRYPT);')
  if mysql -uroot -e "SELECT 1" >/dev/null 2>&1; then
    mysql -uroot <<SQL
ALTER USER 'bagisto'@'127.0.0.1' IDENTIFIED BY '$DB_PASSWORD';
ALTER USER 'bagisto'@'localhost' IDENTIFIED BY '$DB_PASSWORD';
UPDATE bagisto.admins SET password='$HASH' WHERE email='admin@example.com';
ALTER USER 'root'@'localhost' IDENTIFIED BY '$DB_ROOT_PASSWORD';
SQL
    log "set this install's database and admin passwords (they replaced the image's shipped ones)"
  fi
  mysql -uroot -p"$DB_ROOT_PASSWORD" -e "SELECT 1" >/dev/null 2>&1 && touch "$MARK"
  mysqladmin -uroot -p"$DB_ROOT_PASSWORD" shutdown >/dev/null 2>&1 || true
  wait || true
fi

export DB_HOST=127.0.0.1 DB_DATABASE=bagisto DB_USERNAME=bagisto DB_PASSWORD
PUBLIC_URL=${PUBLIC_URL:-http://localhost:7528}
export APP_URL=${APP_URL:-$PUBLIC_URL}
[ -n "${APP_TIMEZONE:-}" ] || { [ -n "${TZ:-}" ] && export APP_TIMEZONE=$TZ; } || true

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")/admin"
cred_add EMAIL "admin@example.com"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "This is the store admin's first password, made for your install. Change the email and password in the admin under My Account."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1/health &

exec /usr/local/bin/entrypoint.sh "$@"
