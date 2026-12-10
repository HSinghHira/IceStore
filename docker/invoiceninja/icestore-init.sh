#!/bin/bash
# IceStore start script for Invoice Ninja. Runs as root, once per start:
#
#   - /data/state/secrets.env: APP_KEY, the database password and the first
#     admin password, made on first start.
#   - PUBLIC_URL becomes APP_URL. While it still says [ZIMAOS-IP-ADDRESS],
#     other addresses get a page saying what to set.
#   - Every blank variable is dropped, so Invoice Ninja uses its default
#     (ZimaOS passes settings left empty as empty strings).
#   - first start: the MariaDB data folder, database and user.
#
# Then MariaDB is started for upstream's init.sh (migrations, first account),
# and /usr/local/sbin/supervisord (supervisord-handoff.sh) hands over to the
# real supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
STATE=$DATA/state
SECRETS=$STATE/secrets.env
STORAGE=${IN_STORAGE:-/var/www/html/storage}
NGINX_DIR=${IN_NGINX_DIR:-/etc/nginx}
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ---- every blank variable: Invoice Ninja's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$STATE" "$DATA/mysql"
(umask 077; touch "$SECRETS")
chmod 600 "$SECRETS"

# ---- public address: Invoice Ninja's APP_URL ----
# The web app calls the API at this address and links in emails and client
# portals use it, so it must be the address people type.
PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7153}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings"
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}
hostport=${hostport%%/*}
host=${hostport%%:*}
log "Invoice Ninja works at $PUBLIC_URL (open it at exactly that address)"

# ---- secrets: made once, kept in /data/state/secrets.env forever ----
# APP_KEY encrypts stored data (gateway keys, passwords): it must never
# change once used. ADMIN_PASSWORD is the first account's password, used
# only on the very first start.
if ! grep -q '^APP_KEY=' "$SECRETS"; then
  echo "APP_KEY=base64:$(openssl rand -base64 32 | tr -d '\n')" >> "$SECRETS"
fi
ensure_secret DB_PASSWORD 16
ensure_secret ADMIN_PASSWORD 9 "In!"
APP_KEY=${APP_KEY:-$(secret APP_KEY)}
DB_PASSWORD=$(secret DB_PASSWORD)
IN_USER_EMAIL=${IN_USER_EMAIL:-admin@example.com}
IN_PASSWORD=${IN_PASSWORD:-$(secret ADMIN_PASSWORD)}

# Upstream's .env, with MariaDB on 127.0.0.1 and no Redis.
export APP_URL=$PUBLIC_URL APP_KEY IN_USER_EMAIL IN_PASSWORD
export APP_ENV=production APP_DEBUG=${APP_DEBUG:-false} IS_DOCKER=true
export REQUIRE_HTTPS=${REQUIRE_HTTPS:-false} TRUSTED_PROXIES=${TRUSTED_PROXIES:-*}
export PDF_GENERATOR=${PDF_GENERATOR:-snappdf} PHANTOMJS_PDF_GENERATION=false
export DB_CONNECTION=mysql DB_HOST=127.0.0.1 DB_PORT=3306 DB_DATABASE=ninja DB_USERNAME=ninja DB_PASSWORD
export CACHE_DRIVER=file SESSION_DRIVER=file QUEUE_CONNECTION=database
export FILESYSTEM_DISK=${FILESYSTEM_DISK:-debian_docker} SCOUT_DRIVER=null
export MAIL_MAILER=${MAIL_MAILER:-log}
export MAIL_FROM_ADDRESS=${MAIL_FROM_ADDRESS:-$IN_USER_EMAIL} MAIL_FROM_NAME=${MAIL_FROM_NAME:-Invoice Ninja}

# ---- CREDENTIALS banner (docker/_common) ----
SHOW_URL=$(cred_url "$PUBLIC_URL")
cred_reset
cred_add URL "$SHOW_URL"
cred_add EMAIL "$IN_USER_EMAIL"
if [ -n "$(sed -n 's/^ADMIN_PASSWORD=//p' "$SECRETS")" ] && [ "$IN_PASSWORD" = "$(secret ADMIN_PASSWORD)" ]; then
  cred_add PASSWORD "$IN_PASSWORD"
else
  cred_add PASSWORD "(the IN_PASSWORD you set)"
fi
cred_note "This is the first login, made on the very first start. Change the password in Settings once you are in."

# ---- nginx: also listen on the PUBLIC_URL port, and the address guard ----
PUBLIC_PORT=""
[[ $hostport == *:* ]] && PUBLIC_PORT=${hostport##*:}
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != 80 ] && [ "$PUBLIC_PORT" != 9000 ] && [ "$PUBLIC_PORT" != 3306 ]; then
  echo "listen $PUBLIC_PORT;" > "$NGINX_DIR/icestore-listen.conf"
else
  : > "$NGINX_DIR/icestore-listen.conf"
fi
case $host in
  localhost|127.0.0.1)
    cat > "$NGINX_DIR/icestore-guard.conf" <<'EOF'
if ($host !~* "^(localhost|127\.0\.0\.1)$") {
    return 503 "Invoice Ninja is not set up for this address yet.\n\nPUBLIC_URL still has no ZimaOS IP in it, so the app would talk to localhost.\n\nOpen the Invoice Ninja app settings in ZimaOS, set PUBLIC_URL to http://$host:7153 and save. The app restarts and then works at that address.\n";
}
EOF
    ;;
  *) : > "$NGINX_DIR/icestore-guard.conf" ;;
esac

# ---- storage folder: the image's skeleton on first start ----
if [ -d /opt/storage-skel ] && [ -z "$(ls -A "$STORAGE" 2>/dev/null)" ]; then
  log "first start: setting up the storage folder"
  cp -a /opt/storage-skel/. "$STORAGE"/
fi

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

# ---- MariaDB ----
mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld
chown -R mysql:mysql "$DATA/mysql"
new_db=0
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --auth-root-authentication-method=socket >/dev/null
  new_db=1
fi
# Running for the migrations in upstream's init.sh; supervisord-handoff.sh
# stops it and supervisord starts it again.
/usr/sbin/mariadbd --user=mysql --datadir="$DATA/mysql" --bind-address=127.0.0.1 --port=3306 \
  --socket=/run/mysqld/mysqld.sock >/dev/null 2>&1 &
for _ in $(seq 1 60); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb --socket=/run/mysqld/mysqld.sock -uroot <<SQL
CREATE DATABASE IF NOT EXISTS ninja CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'ninja'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'ninja'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'ninja'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'ninja'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON ninja.* TO 'ninja'@'127.0.0.1';
GRANT ALL PRIVILEGES ON ninja.* TO 'ninja'@'localhost';
FLUSH PRIVILEGES;
SQL
[ "$new_db" = 1 ] && log "first start: database ready; Invoice Ninja sets up its tables next (a few minutes)"

exec /usr/local/bin/init.sh "$@"
