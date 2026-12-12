#!/bin/bash
# IceStore start script for OpenCut. Makes this install's secrets and the
# self-signed HTTPS certificate, writes the gateway config, gets the
# serverless-redis-http chroot ready, creates the database on first start,
# then hands over to supervisord (postgres, redis, srh, web, gateway).
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/icestore.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/icestore.conf}
HTTP_PORT=8080
TLS_PORT=8443
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

STATE=$DATA/state
mkdir -p "$STATE" "$STATE/tls" "$DATA/postgres" "$DATA/redis"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"
# PG_PASSWORD: the postgres superuser. DB_PASSWORD: the "opencut" role
# (upstream's POSTGRES_USER). AUTH_SECRET: BETTER_AUTH_SECRET. SRH_TOKEN: the
# token the web app uses for the Redis REST bridge (upstream: example_token).
ensure_secret PG_PASSWORD 16
ensure_secret DB_PASSWORD 16
ensure_secret AUTH_SECRET 32
ensure_secret SRH_TOKEN 24
PG_PASSWORD=$(secret PG_PASSWORD)
DB_PASSWORD=$(secret DB_PASSWORD)

# Blank settings from the app settings mean "use the default".
for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do unset "$v"; done

# ---- environment for every program (supervisord passes it on) ----
# From upstream's docker-compose.yml and apps/web/.env.example, with every
# service inside this container.
export NODE_ENV=production
export DATABASE_URL="postgresql://opencut:${DB_PASSWORD}@127.0.0.1:5432/opencut"
export BETTER_AUTH_SECRET=$(secret AUTH_SECRET)
export SRH_TOKEN=$(secret SRH_TOKEN)
export UPSTASH_REDIS_REST_URL=http://127.0.0.1:8079
export UPSTASH_REDIS_REST_TOKEN=$SRH_TOKEN
# Only used for sign-in, which the editor doesn't use yet; the page itself
# works from any address.
export NEXT_PUBLIC_SITE_URL=https://localhost:7259
export NEXT_PUBLIC_MARBLE_API_URL=https://api.marblecms.com
# OpenCut's own blog (Marble CMS); a self-hosted copy has no key.
export MARBLE_WORKSPACE_KEY=${MARBLE_WORKSPACE_KEY:-placeholder}
# Sound search in the editor (freesound.org). Upstream requires both to be
# set, so blank means "no sound search", not a missing setting.
export FREESOUND_CLIENT_ID=${FREESOUND_CLIENT_ID:-}
export FREESOUND_API_KEY=${FREESOUND_API_KEY:-}
if [ -n "$FREESOUND_API_KEY" ]; then
  log "sound search is on (FREESOUND_API_KEY is set)"
else
  log "sound search is off: add FREESOUND_CLIENT_ID and FREESOUND_API_KEY in the app settings to turn it on"
fi

# ---- HTTPS ----
# The editor keeps your media in the browser's private storage and decodes
# and encodes video with WebCodecs. Browsers only allow both on https pages
# or on localhost, so the gateway also serves https with a certificate made
# here (put your own cert.pem and key.pem in state/tls to replace it).
HTTPS_PORT=${HTTPS_PORT:-7259}
if ! [[ $HTTPS_PORT =~ ^[0-9]+$ ]]; then
  log "HTTPS_PORT must be a number (got: $HTTPS_PORT); using 7259"
  HTTPS_PORT=7259
fi
CERT=$STATE/tls/cert.pem
KEY=$STATE/tls/key.pem
if [ ! -s "$CERT" ] || [ ! -s "$KEY" ]; then
  log "first start: making a self-signed HTTPS certificate"
  openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -subj "/CN=OpenCut on IceStore" \
    -keyout "$KEY" -out "$CERT" >/dev/null 2>&1
  chmod 600 "$KEY"
fi

# http to https: browsers that open the http port by the server's address
# (not localhost, and not through a reverse proxy that says it used https)
# are sent to the https port, where the editor works.
case ${OPENCUT_HTTPS_REDIRECT:-true} in
  false|False|FALSE|0|no|off)
    HTTPS_REDIRECT=""
    log "OPENCUT_HTTPS_REDIRECT is off: the http port does not send browsers to https" ;;
  *)
    HTTPS_REDIRECT="if (\$icestore_to_https) { return 302 https:\/\/\$host:$HTTPS_PORT\$request_uri; }"
    log "browsers that open the http port are sent to https on port $HTTPS_PORT" ;;
esac

sed_escape() { printf '%s' "$1" | sed -e 's/[\/&]/\\&/g'; }
sed -e "s/@GATEWAY_PORT@/$HTTP_PORT/g" -e "s/@TLS_PORT@/$TLS_PORT/g" \
    -e "s/@HTTPS_REDIRECT@/$HTTPS_REDIRECT/g" \
    -e "s/@TLS_CERT@/$(sed_escape "$CERT")/g" -e "s/@TLS_KEY@/$(sed_escape "$KEY")/g" \
    "$NGINX_TPL" > "$NGINX_OUT"

# ---- CREDENTIALS banner, printed on every start once the app answers ----
cred_reset
cred_add URL "https://<your ZimaOS IP>:$HTTPS_PORT/projects"
cred_note "No account needed: projects and media stay in your browser, on that device."
cred_note "The certificate is self-signed: accept the browser's warning once."
cred_note "Use a recent Chrome or Edge; other browsers may lack video export."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  env | grep -E '^(NODE_ENV|DATABASE_URL|BETTER_AUTH_|UPSTASH_|NEXT_PUBLIC_|MARBLE_|FREESOUND_|SRH_)' \
    | sed -e 's/\(SECRET\|TOKEN\|KEY\)=.*/\1=***/' -e 's/opencut:[0-9a-f]*@/opencut:***@/'
  log "dry run finished"
  exit 0
fi

# ---- serverless-redis-http runs from /opt/rootfs/srh with chroot ----
prep_chroots
chown -R redis:redis "$DATA/redis"

# ---- first start: the database (upstream's POSTGRES_USER/DB opencut) ----
pg_setup /usr/libexec/postgresql17
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE opencut LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE opencut OWNER opencut;"
  pg_stop_local
  log "first start: database ready"
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
