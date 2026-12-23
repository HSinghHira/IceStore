#!/bin/sh
# IceStore start script for LinkAce. Runs as root:
#   - /data/secrets.env: APP_KEY, made on first start (upstream's image
#     ships a placeholder in /app/.env);
#   - /data/database.sqlite and LinkAce's uploads and logs in /data;
#   - any host name is accepted (TRUSTED_HOSTS), so it opens by IP address;
#   - /data goes to www-data, which upstream runs as.
# Then upstream's supervisord (PHP-FPM and Caddy) runs as www-data. The
# setup wizard runs the migrations and makes the first user.
set -eu

DATA=/data
SECRETS=$DATA/secrets.env
mkdir -p "$DATA/storage/logs"
[ -d "$DATA/storage/app" ] || cp -a /opt/linkace-storage-app.dist "$DATA/storage/app"
[ -e "$DATA/database.sqlite" ] || : > "$DATA/database.sqlite"
touch "$SECRETS"
chmod 600 "$SECRETS"
if ! grep -q '^APP_KEY=' "$SECRETS"; then
  echo "APP_KEY=base64:$(openssl rand -base64 32)" >> "$SECRETS"
  echo "[icestore] first start: made APP_KEY"
fi
if [ -z "${APP_KEY:-}" ]; then
  APP_KEY=$(sed -n 's/^APP_KEY=//p' "$SECRETS")
fi
export APP_KEY
# The image's .env still has the placeholder key; the environment wins in
# Laravel, but keep the file from saying otherwise.
sed -i "s|^APP_KEY=.*|APP_KEY=$APP_KEY|" /app/.env

# Blank settings mean LinkAce's default.
for v in APP_URL MAIL_MAILER MAIL_HOST MAIL_PORT MAIL_USERNAME MAIL_PASSWORD \
         MAIL_ENCRYPTION MAIL_FROM_ADDRESS MAIL_FROM_NAME; do
  eval "val=\${$v:-}"
  [ -n "$val" ] || unset "$v"
done

# LinkAce only answers to the host in APP_URL (http://localhost) unless
# TRUSTED_HOSTS says otherwise; ZimaOS apps open by IP address, so any
# host is allowed unless you set TRUSTED_HOSTS.
export TRUSTED_HOSTS="${TRUSTED_HOSTS:-.+}"
# Caddy keeps its state under $HOME.
export HOME=/data/home
mkdir -p "$HOME"

chown -R www-data:www-data "$DATA" /app/.env

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  echo "[icestore] dry run: key ready, stopping"
  exit 0
fi

# PHP-FPM reopens /dev/stderr; give www-data the container's output.
chown www-data "/proc/$$/fd/1" "/proc/$$/fd/2"
exec setpriv --reuid=www-data --regid=www-data --init-groups "$@"
