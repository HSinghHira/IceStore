#!/bin/bash
# IceStore start script for Portabase.
#   - PROJECT_SECRET and the internal PostgreSQL password are made once and
#     kept in /data/secrets.env (upstream ships one fixed database password).
#   - PROJECT_URL must be the address people open: the web app sends its
#     sign-in calls there. While it still says [ZIMAOS-IP-ADDRESS], Portabase
#     runs on http://localhost:7443 and every other address gets a short note
#     that says what to set.
#   - Then upstream's own entrypoint starts PostgreSQL, tusd, Next.js and nginx.
set -eu

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
touch "$SECRETS"; chmod 600 "$SECRETS"
ensure_secret PROJECT_SECRET 32
ensure_secret DB_PASS 24
export PROJECT_SECRET="${PROJECT_SECRET:-$(secret PROJECT_SECRET)}"
export POSTGRES_PASSWORD="$(secret DB_PASS)"
unset POSTGRES_USER POSTGRES_DB

GUARD=/etc/nginx/icestore-guard.conf
PROJECT_URL=${PROJECT_URL:-}
case $PROJECT_URL in
  ""|*ZIMAOS-IP-ADDRESS*)
    log "PROJECT_URL still says [ZIMAOS-IP-ADDRESS]: replace it with your ZimaOS IP in the app settings, like http://192.168.1.20:7443"
    PROJECT_URL=http://localhost:7443
    cat > "$GUARD" <<'NOTE'
if ($host !~* "^(localhost|127\.0\.0\.1)$") {
    return 503 "Portabase needs its address first.\n\nOpen this app's settings in ZimaOS, set PROJECT_URL to http://$host:7443 and save.\n";
}
NOTE
    ;;
  *)
    PROJECT_URL=${PROJECT_URL%/}
    : > "$GUARD" ;;
esac
export PROJECT_URL

# Leave settings that were added blank to Portabase's own defaults.
for v in TELEMETRY SKIP_ONBOARDING TRUSTED_DOMAINS SMTP_HOST SMTP_PORT SMTP_USER SMTP_PASSWORD SMTP_FROM SMTP_SECURE; do
  [ -z "${!v:-}" ] && unset "$v"
done

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run: PROJECT_URL=$PROJECT_URL"
  exit 0
fi

exec sh /app/app-prod-entrypoint.sh "$@"
