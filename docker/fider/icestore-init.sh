#!/bin/bash
# IceStore start script for Fider. Runs as root, once per start:
#
#   - /data/secrets.env: JWT_SECRET and the database password, made on first
#     start. JWT_SECRET set in the app settings wins.
#   - BASE_URL: the address in Fider's sign-in emails. While it still has
#     [ZIMAOS-IP-ADDRESS], localhost is used and the log says what to do.
#   - Email: Fider signs people in with email links. With no EMAIL_SMTP_HOST
#     (and no Mailgun or AWS SES) the emails go to the built-in Mailpit, whose
#     inbox is on port 7657.
#   - Every other blank variable is dropped, so Fider uses its default.
#   - first start: initdb and the fider database and role.
#
# Then supervisord runs PostgreSQL, Mailpit and Fider (svc.sh).
set -euo pipefail

DATA=${FIDER_DATA:-/data}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

mkdir -p "$DATA/postgres" "$DATA/mailpit"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret JWT_SECRET 32
ensure_secret DB_PASSWORD 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
[ -n "${JWT_SECRET:-}" ] || JWT_SECRET=$(secret JWT_SECRET)
DB_PASSWORD=$(secret DB_PASSWORD)
DATABASE_URL="postgres://fider:${DB_PASSWORD}@127.0.0.1:5432/fider?sslmode=disable"
export JWT_SECRET DB_PASSWORD DATABASE_URL PG_PASSWORD

# ---- BASE_URL ----
BASE_URL=${BASE_URL:-http://[ZIMAOS-IP-ADDRESS]:7656}
case $BASE_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "BASE_URL is still $BASE_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7656. Until then the links in Fider's emails point at localhost."
    BASE_URL=${BASE_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export BASE_URL

# ---- email: your own server, or the built-in Mailpit ----
[ -n "${EMAIL_NOREPLY:-}" ] || EMAIL_NOREPLY=noreply@fider.local
export EMAIL_NOREPLY
if [ -z "${EMAIL_SMTP_HOST:-}" ] && [ -z "${EMAIL_MAILGUN_API:-}" ] && [ -z "${EMAIL_AWSSES_REGION:-}" ] && [ -z "${EMAIL:-}" ]; then
  BUILTIN_MAIL=1
  EMAIL=smtp
  EMAIL_SMTP_HOST=127.0.0.1
  EMAIL_SMTP_PORT=1025
  EMAIL_SMTP_ENABLE_STARTTLS=false
  export EMAIL EMAIL_SMTP_HOST EMAIL_SMTP_PORT EMAIL_SMTP_ENABLE_STARTTLS
  log "no EMAIL_SMTP_HOST set: Fider's emails (sign-in links) go to the built-in Mailpit inbox on port 7657."
else
  BUILTIN_MAIL=
  # Fider refuses to start with an SMTP host and no port.
  if [ -n "${EMAIL_SMTP_HOST:-}" ] && [ -z "${EMAIL_SMTP_PORT:-}" ]; then
    EMAIL_SMTP_PORT=587
    export EMAIL_SMTP_PORT
  fi
fi

# ---- every other blank variable: Fider's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# trial run outside Docker: stop before the database
[ -n "${AIO_DRY_RUN:-}" ] && { env | grep -E '^(BASE_URL|EMAIL)' | grep -v PASSWORD; exit 0; }

# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE fider LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE fider OWNER fider;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "$BASE_URL")"
if [ -n "$BUILTIN_MAIL" ]; then
  cred_add "MAIL INBOX" "http://<your ZimaOS IP>:7657"
  cred_note "Fider signs you in with an email link. Until you set EMAIL_SMTP_HOST, open the mail inbox above to click it."
fi
cred_note "First visit: fill in your name, email and site name to make the admin account."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
