#!/bin/sh
# IceStore start script for InvoiceShelf. Runs as root, prepares
# /var/www/html/storage, then hands over to upstream's entrypoint as
# www-data (82), the user upstream runs as.
set -eu

S=/var/www/html/storage
mkdir -p "$S"
# Fill in what the image ships (PDF templates, fonts), never overwriting.
# (BusyBox cp -an stops at the first folder that exists.)
(
  cd /opt/invoiceshelf-storage.dist
  find . -type d -exec mkdir -p "$S/{}" \;
  find . -type f | while read -r f; do
    [ -e "$S/$f" ] || cp -p "$f" "$S/$f"
  done
)
mkdir -p "$S/app"
chown -R 82:82 "$S" /var/www/html/bootstrap/cache
# The setup wizard asks for 775 on these, as upstream sets when run as root.
chmod -R 775 "$S" /var/www/html/bootstrap/cache

export DB_CONNECTION="${DB_CONNECTION:-sqlite}"
if [ "$DB_CONNECTION" = sqlite ]; then
  export DB_DATABASE="${DB_DATABASE:-$S/app/database.sqlite}"
fi
export APP_ENV="${APP_ENV:-production}" APP_DEBUG="${APP_DEBUG:-false}"
export CACHE_STORE="${CACHE_STORE:-file}" SESSION_DRIVER="${SESSION_DRIVER:-file}"
# The web app signs in with Laravel Sanctum, which only keeps a session for
# requests from its "stateful" hosts. Any host, so it works by IP address.
export SANCTUM_STATEFUL_DOMAINS="${SANCTUM_STATEFUL_DOMAINS:-*}"
export APP_URL="${APP_URL:-http://localhost:7438}"
case $APP_URL in
  *ZIMAOS-IP-ADDRESS*)
    echo "[icestore] APP_URL still says [ZIMAOS-IP-ADDRESS]; using http://localhost:7438 until you set your ZimaOS IP address."
    APP_URL=http://localhost:7438 ;;
esac

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  echo "[icestore] dry run: storage ready, stopping"
  exit 0
fi

# Upstream runs as www-data, and its setup wizard must be able to write
# .env, so hand over as that user (the output too: PHP-FPM reopens it).
chown 82 "/proc/$$/fd/1" "/proc/$$/fd/2"
exec /command/s6-setuidgid www-data docker-php-serversideup-entrypoint "$@"
