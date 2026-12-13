#!/bin/bash
# IceStore start script for plMail. Runs as root, once per start:
#
#   - upstream's generate-secrets: APP_SECRET, APP_ENCRYPTION_KEY,
#     MERCURE_JWT_SECRET and POSTGRES_PASSWORD, made on first start and kept
#     in /app/var/data/secrets/generated.env (back it up with the database).
#   - first start: initdb, the app role and database, and the extensions
#     plMail's migrations ask for.
#   - blank settings from the app settings are unset, so plMail's own
#     defaults apply.
#
# Then supervisord runs PostgreSQL and plMail (svc.sh). The first account is
# made on plMail's own setup screen, so there is no password to print.
set -euo pipefail

DATA=${APP_STORAGE_DIR:-/app/var/data}
PGDATA_DIR=${PLMAIL_PGDATA:-/var/lib/plmail/postgres}
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA" "$APP_SECRETS_DIR" "$PGDATA_DIR"

# ---- settings: blank means plMail's default ----
# The time zone shown to people who never picked one follows ZimaOS's.
if [ -z "${APP_DEFAULT_TIMEZONE:-}" ] && [ -n "${TZ:-}" ]; then
  export APP_DEFAULT_TIMEZONE="$TZ"
fi
for v in APP_PUBLIC_URL APP_DEFAULT_TIMEZONE MAILER_DSN TRUSTED_PROXIES \
         GOOGLE_OAUTH_CLIENT_ID GOOGLE_OAUTH_CLIENT_SECRET \
         GMAIL_PUBSUB_TOPIC GMAIL_PUBSUB_VERIFICATION_TOKEN \
         MICROSOFT_OAUTH_CLIENT_ID MICROSOFT_OAUTH_CLIENT_SECRET MICROSOFT_OAUTH_TENANT \
         OIDC_ISSUER OIDC_CLIENT_ID OIDC_CLIENT_SECRET OIDC_BUTTON_LABEL OIDC_SCOPES \
         OIDC_AUTO_CREATE OIDC_REQUIRE_VERIFIED_EMAIL OIDC_DISABLE_PASSWORD_LOGIN \
         VAPID_SUBJECT PUSH_ALLOWED_HOSTS APP_FEEDBACK_TO APP_DB_LOG_LEVEL \
         DATABASE_URL APP_SECRET APP_ENCRYPTION_KEY MERCURE_JWT_SECRET; do
  [ -n "${!v:-}" ] || unset "$v"
done

# ---- secrets (upstream's script: idempotent, keeps what is there) ----
generate-secrets
POSTGRES_PASSWORD=$(sed -n 's/^POSTGRES_PASSWORD=//p' "$APP_SECRETS_FILE")
[ -n "$POSTGRES_PASSWORD" ] || { log "no POSTGRES_PASSWORD in $APP_SECRETS_FILE"; exit 1; }
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket

# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/18/bin "$PGDATA_DIR"
# The marker is written only once the role, database and extensions exist, so
# a first start that was cut off half way finishes the setup on the next one.
READY=$PGDATA_DIR/.icestore-ready
if [ ! -f "$READY" ]; then
  if pg_is_new; then
    log "first start: creating the database"
    pg_initdb --data-checksums
  fi
  pg_start_local
  pg_psql <<SQL
SELECT 'CREATE ROLE ${POSTGRES_USER} LOGIN PASSWORD ''${POSTGRES_PASSWORD}'''
  WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '${POSTGRES_USER}') \gexec
SELECT 'CREATE DATABASE ${POSTGRES_DB} OWNER ${POSTGRES_USER}'
  WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = '${POSTGRES_DB}') \gexec
SQL
  # The extensions need a superuser; plMail's own CREATE EXTENSION IF NOT
  # EXISTS then finds them there. pg_trgm, btree_gist and pg_stat_statements
  # ship in the postgresql-18 package itself, vector in postgresql-18-pgvector.
  pg_psql -d "$POSTGRES_DB" \
          -c "CREATE EXTENSION IF NOT EXISTS pg_trgm;" \
          -c "CREATE EXTENSION IF NOT EXISTS btree_gist;" \
          -c "CREATE EXTENSION IF NOT EXISTS pg_stat_statements;" \
          -c "CREATE EXTENSION IF NOT EXISTS vector;"
  pg_stop_local
  touch "$READY"
fi
export POSTGRES_PASSWORD

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7263"
cred_note "No password here: open the address and make your account on the setup screen."
cred_note "Back up /DATA/AppData/plmail: secrets/generated.env unlocks the mail passwords in the database."

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
