#!/bin/bash
# IceStore start script for Krayin CRM. Runs as root on every start:
#
#   - /icestore/secrets.env: APP_KEY and ADMIN_PASSWORD, made on the first start.
#   - /icestore/mysql and /icestore/storage: copied from the image when empty.
#   - after MySQL is up, the admin password is set while it is still upstream's
#     default (admin123).
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret APP_KEY_RAW 32
ensure_secret ADMIN_PASSWORD 12
[ -n "${APP_KEY_RAW:-}" ] || APP_KEY_RAW=$(secret APP_KEY_RAW)
[ -n "$APP_KEY_RAW" ] || { log "could not make APP_KEY_RAW"; exit 1; }
export APP_KEY_RAW
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
[ -n "$ADMIN_PASSWORD" ] || { log "could not make ADMIN_PASSWORD"; exit 1; }
export ADMIN_PASSWORD

# ---- app settings ----
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: copying the database from the image"
  cp -a /opt/krayin-seed-mysql "$DATA/mysql"
fi
if [ ! -d "$DATA/storage/framework" ]; then
  cp -a /opt/krayin-seed-storage "$DATA/storage"
fi
chown -R mysql:mysql "$DATA/mysql"
chown -R www-data:www-data "$DATA/storage"
export APP_KEY="base64:$(printf '%s' "$APP_KEY_RAW" | head -c 32 | base64 -w0)"
export APP_URL=${APP_URL:-http://localhost:7828}
(cd /var/www/laravel-crm && sed -i "s|^APP_KEY=.*|APP_KEY=${APP_KEY}|" .env && php artisan optimize:clear >/dev/null 2>&1 || true)
# upstream ships admin@example.com / admin123; give it this install's password
DEFAULT_HASH='$2y$10$rmyIWAsfrPF6meqGZ2MmVuvPE0bTO6zUUallopBGOogtzQ5/rIjJC'
NEW_HASH=$(php -r 'echo password_hash($argv[1], PASSWORD_BCRYPT);' "$ADMIN_PASSWORD")
(
  for i in $(seq 1 120); do
    [ -S /run/mysqld/mysqld.sock ] && mysql -uroot -e 'SELECT 1' >/dev/null 2>&1 && break
    sleep 2
  done
  mysql -uroot krayin -e "UPDATE users SET password='$NEW_HASH' WHERE email='admin@example.com' AND password='$DEFAULT_HASH';" \
    || log "could not set the admin password"
) &

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7828")"
cred_add "Sign in" "/admin/login"
cred_add "Email" "admin@example.com"
cred_add "Password" "$ADMIN_PASSWORD"

/usr/local/lib/icestore/credentials.sh http://127.0.0.1/admin/login &
exec /usr/local/bin/entrypoint.sh /usr/bin/supervisord -n -c /etc/supervisor/supervisord.conf
