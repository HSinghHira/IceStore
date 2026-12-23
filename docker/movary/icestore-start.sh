#!/bin/bash
# IceStore start script for Movary. Runs as root:
#
#   - /app/storage/.icestore-secrets.env: APPLICATION_SECRET (64 hex
#     characters, which upstream requires), made on first start.
#   - hands /app/storage (the SQLite database, logs and images) to
#     Movary's user, 3000:3000, since ZimaOS makes the folder as root.
# Then upstream's entrypoint runs as that user: migrations, then nginx,
# PHP-FPM and the job worker.
set -euo pipefail

STORAGE=/app/storage
SECRETS=$STORAGE/.icestore-secrets.env
mkdir -p "$STORAGE"
touch "$SECRETS"
chmod 600 "$SECRETS"
if ! grep -q '^APPLICATION_SECRET=' "$SECRETS"; then
  echo "APPLICATION_SECRET=$(openssl rand -hex 32)" >> "$SECRETS"
  echo "[icestore] first start: made APPLICATION_SECRET"
fi
if [ -z "${APPLICATION_SECRET:-}" ]; then
  APPLICATION_SECRET=$(sed -n 's/^APPLICATION_SECRET=//p' "$SECRETS")
fi
export APPLICATION_SECRET

# Blank settings mean Movary's default (it rejects some empty values).
for v in TMDB_API_KEY APPLICATION_URL APPLICATION_NAME TIMEZONE ENABLE_REGISTRATION \
         REGISTRATION_DEFAULT_USER_ENABLED EMAIL_ENABLED SMTP_HOST SMTP_PORT \
         SMTP_FROM_ADDRESS SMTP_ENCRYPTION SMTP_WITH_AUTH SMTP_USER SMTP_PASSWORD \
         PLEX_IDENTIFIER JELLYFIN_DEVICE_ID LOG_LEVEL; do
  [ -n "${!v:-}" ] || unset "$v"
done
if [ -z "${TIMEZONE:-}" ] && [ -n "${TZ:-}" ]; then
  export TIMEZONE=$TZ
fi

# The storage symlink and Movary's folders inside storage.
for d in app/public logs; do mkdir -p "$STORAGE/$d"; done
chown -R 3000:3000 "$STORAGE"

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  echo "[icestore] dry run: secret ready, stopping"
  exit 0
fi

# php-fpm and nginx reopen /dev/stderr; give them the container's output.
chown 3000:3000 "/proc/$$/fd/1" "/proc/$$/fd/2"
exec setpriv --reuid=3000 --regid=3000 --init-groups /usr/local/bin/entrypoint.sh "$@"
