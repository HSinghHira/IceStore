#!/bin/bash
# IceStore start script for GPT to PDF. Makes this install's secrets, checks
# whether Chromium's sandbox can run, creates the database on first start,
# then hands over to supervisord (postgres, web, gateway).
set -euo pipefail

DATA=${AIO_DATA:-/data}
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
LOG_TAG=icestore

STATE=$DATA/state
mkdir -p "$STATE" "$DATA/postgres"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"
# PG_PASSWORD: the postgres superuser. DB_PASSWORD: the "gptpdf" role.
# RATE_LIMIT_SECRET: keys the per-visitor rate limits (upstream wants 32+
# characters and refuses to make PDFs without it).
ensure_secret PG_PASSWORD 16
ensure_secret DB_PASSWORD 16
ensure_secret RATE_LIMIT_SECRET 32
PG_PASSWORD=$(secret PG_PASSWORD)
DB_PASSWORD=$(secret DB_PASSWORD)

# Blank settings from the app settings mean "use the default".
for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do unset "$v"; done

# ---- environment for every program (supervisord passes it on) ----
# From upstream's .env.example, with the database inside this container.
export NODE_ENV=production
export DATABASE_URL="postgresql://gptpdf:${DB_PASSWORD}@127.0.0.1:5432/gptpdf"
if [ -n "${RATE_LIMIT_SECRET:-}" ] && [ "${#RATE_LIMIT_SECRET}" -lt 32 ]; then
  log "RATE_LIMIT_SECRET must have at least 32 characters; using this install's own one instead"
  unset RATE_LIMIT_SECRET
fi
export RATE_LIMIT_SECRET=${RATE_LIMIT_SECRET:-$(secret RATE_LIMIT_SECRET)}
# nginx in front sets X-Forwarded-For to the visitor's address: one hop.
export TRUST_PROXY_HOPS=1
# Upstream reads these itself when set (blank ones were unset above):
# RATE_LIMIT_GENERATE_DAILY_BUDGET RATE_LIMIT_STATS_DAILY_BUDGET
# RATE_LIMIT_TELEMETRY_DAILY_BUDGET DEPLOYMENT_VERSION

# ---- Chromium's sandbox needs user namespaces; Docker's default seccomp
# ---- profile blocks them. Use the sandbox when it works. ----
if [ "${GPTPDF_NO_SANDBOX:-}" = 1 ]; then
  log "GPTPDF_NO_SANDBOX=1: Chromium runs without its sandbox"
elif setpriv --reuid=node --regid=node --init-groups unshare --user --map-root-user true >/dev/null 2>&1; then
  export GPTPDF_NO_SANDBOX=0
else
  export GPTPDF_NO_SANDBOX=1
  log "Chromium's sandbox can't run in this container (no user namespaces); PDFs are rendered without it"
fi

# ---- CREDENTIALS banner, printed on every start once the app answers ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7332"
cred_note "No sign-in: paste a public ChatGPT share link (chatgpt.com/share/...) and download the PDF."
cred_note "Anyone who can open this address can use it. Keep it on your home network."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  env | grep -E '^(NODE_ENV|DATABASE_URL|RATE_LIMIT_|TRUST_PROXY_HOPS|GPTPDF_|DEPLOYMENT_VERSION)' \
    | sed -e 's/\(SECRET\)=.*/\1=***/' -e 's/gptpdf:[0-9a-f]*@/gptpdf:***@/'
  log "dry run finished"
  exit 0
fi

# ---- first start: the database ----
pg_setup /usr/lib/postgresql/17/bin
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE gptpdf LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE gptpdf OWNER gptpdf;"
  pg_stop_local
  log "first start: database ready"
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
