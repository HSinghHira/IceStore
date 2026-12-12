#!/bin/bash
# IceStore start script for Overleaf (the image's ENTRYPOINT). Once per start:
#   - every blank variable is dropped, so Overleaf uses its default (ZimaOS
#     passes settings left empty as empty strings, and Overleaf reads some,
#     like OVERLEAF_SECURE_COOKIE, as "on" whenever they are set at all);
#   - /var/lib/overleaf/icestore/secrets.env: the invite token secret and the
#     secrets Overleaf's services share, made on first start and kept, so an
#     update does not sign everyone out;
#   - PUBLIC_URL becomes OVERLEAF_SITE_URL (links in emails and invites);
#   - MongoDB (one-node replica set "overleaf") and Redis start on 127.0.0.1,
#     each in a loop that starts it again if it stops;
#   - the CREDENTIALS box, optional TeX Live packages, then upstream's
#     /sbin/my_init, which runs Overleaf's own start-up steps and services.
set -euo pipefail

DATA=${AIO_DATA:-/var/lib/overleaf}
STATE=$DATA/icestore
SECRETS=$STATE/secrets.env
CONTAINER_ENV=${AIO_CONTAINER_ENV:-/etc/container_environment}
LOG_DIR=${AIO_LOG_DIR:-/var/log/overleaf}
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$STATE" "$DATA/mongo" "$DATA/redis" "$LOG_DIR"
(umask 077; touch "$SECRETS")
chmod 600 "$SECRETS"

# OVERLEAF_INVITE_TOKEN_SECRET is required by Overleaf 6 (it refuses to start
# without it). The other four are the ones upstream's
# /etc/my_init.d/100_generate_secrets.sh would make again for every new
# container; set here, they stay the same across updates.
ensure_b64 OVERLEAF_INVITE_TOKEN_SECRET 32
ensure_secret WEB_API_PASSWORD 24
ensure_secret STAGING_PASSWORD 24
ensure_secret CRYPTO_RANDOM 32
ensure_secret OT_JWT_AUTH_KEY 32

export OVERLEAF_INVITE_TOKEN_SECRET=${OVERLEAF_INVITE_TOKEN_SECRET:-$(secret OVERLEAF_INVITE_TOKEN_SECRET)}
export WEB_API_PASSWORD=$(secret WEB_API_PASSWORD)
export STAGING_PASSWORD=$(secret STAGING_PASSWORD)
export V1_HISTORY_PASSWORD=$STAGING_PASSWORD
export CRYPTO_RANDOM=$(secret CRYPTO_RANDOM)
export OT_JWT_AUTH_KEY=$(secret OT_JWT_AUTH_KEY)

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7262}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL still says [ZIMAOS-IP-ADDRESS]: put your ZimaOS IP there in the app settings for working email and invite links"
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
export PUBLIC_URL
export OVERLEAF_SITE_URL=${OVERLEAF_SITE_URL:-$PUBLIC_URL}
log "links in emails and invites use $OVERLEAF_SITE_URL"

# Behind an https reverse proxy: trust its X-Forwarded-* headers and mark the
# session cookie Secure, as upstream's docs say, unless set by hand.
case $OVERLEAF_SITE_URL in
  https://*)
    export OVERLEAF_BEHIND_PROXY=${OVERLEAF_BEHIND_PROXY:-true}
    export OVERLEAF_SECURE_COOKIE=${OVERLEAF_SECURE_COOKIE:-true} ;;
esac

# The databases inside this container (upstream's compose calls them mongo
# and redis), and the defaults from upstream's docker-compose.yml.
export OVERLEAF_MONGO_URL=${OVERLEAF_MONGO_URL:-mongodb://127.0.0.1:27017/sharelatex}
export OVERLEAF_REDIS_HOST=${OVERLEAF_REDIS_HOST:-127.0.0.1}
export REDIS_HOST=${REDIS_HOST:-$OVERLEAF_REDIS_HOST}
export OVERLEAF_REDIS_PORT=${OVERLEAF_REDIS_PORT:-6379}
export REDIS_PORT=${REDIS_PORT:-$OVERLEAF_REDIS_PORT}
export OVERLEAF_APP_NAME=${OVERLEAF_APP_NAME:-Overleaf Community Edition}
export ENABLED_LINKED_FILE_TYPES=${ENABLED_LINKED_FILE_TYPES:-project_file,project_output_file}
export ENABLE_CONVERSIONS=${ENABLE_CONVERSIONS:-true}
export EMAIL_CONFIRMATION_DISABLED=${EMAIL_CONFIRMATION_DISABLED:-true}

# my_init keeps every variable it saw in /etc/container_environment and reads
# them back on the next start of the same container. Clear it, so a setting
# removed in ZimaOS is really gone; my_init writes the current ones again.
if [ -d "$CONTAINER_ENV" ]; then
  find "$CONTAINER_ENV" -mindepth 1 -maxdepth 1 -type f -delete
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "FIRST ADMIN" "$(cred_url "$PUBLIC_URL")/launchpad"
cred_note "Open /launchpad once to make the first admin account (email and password of your choice). Then add other people under Admin > Manage Users."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

# ---- MongoDB and Redis ----
chown -R mongodb:mongodb "$DATA/mongo"
chown -R redis:redis "$DATA/redis"
# mongod runs as mongodb and writes its own log file (logrotate in the image
# rotates /var/log/overleaf/*.log); the last lines go to the app log when it stops.
MONGO_LOG=$LOG_DIR/mongod.log
touch "$MONGO_LOG"
chown mongodb:mongodb "$MONGO_LOG"

keep_running() { # name, command...: start it again whenever it stops
  local name=$1; shift
  (
    while true; do
      "$@" || true
      if [ "$name" = mongodb ]; then
        log "mongodb stopped; the last lines of $MONGO_LOG:"
        tail -n 20 "$MONGO_LOG" | sed 's/^/[mongodb] /' || true
      fi
      log "$name stopped, starting it again in 3 seconds"
      sleep 3
    done
  ) &
}

keep_running mongodb setpriv --reuid=mongodb --regid=mongodb --init-groups \
  /usr/local/bin/mongod --replSet overleaf --bind_ip 127.0.0.1 --port 27017 \
  --dbpath "$DATA/mongo" --quiet --logpath "$MONGO_LOG" --logappend
keep_running redis setpriv --reuid=redis --regid=redis --init-groups \
  /usr/bin/redis-server --bind 127.0.0.1 --port 6379 --dir "$DATA/redis" \
  --appendonly yes --daemonize no --loglevel warning

mongo_eval() { mongosh --quiet --host 127.0.0.1 --port 27017 --eval "$1"; }

log "waiting for MongoDB"
for _ in $(seq 1 120); do
  mongo_eval 'db.runCommand({ ping: 1 }).ok' >/dev/null 2>&1 && break
  sleep 1
done
state=$(mongo_eval 'try { rs.status().ok } catch (e) { e.codeName }' 2>/dev/null || true)
if [ "$state" = NotYetInitialized ]; then
  log "first start: making the MongoDB replica set"
  mongo_eval 'rs.initiate({ _id: "overleaf", members: [{ _id: 0, host: "127.0.0.1:27017" }] })' >/dev/null
fi
ready=""
for _ in $(seq 1 120); do
  if [ "$(mongo_eval 'db.hello().isWritablePrimary' 2>/dev/null || true)" = true ]; then
    ready=1; break
  fi
  sleep 1
done
if [ -z "$ready" ]; then
  log "MongoDB did not become ready in time; the last lines of $MONGO_LOG:"
  tail -n 40 "$MONGO_LOG" | sed 's/^/[mongodb] /' || true
  exit 1
fi
log "MongoDB is ready"

ready=""
for _ in $(seq 1 60); do
  if (exec 3<>/dev/tcp/127.0.0.1/6379) 2>/dev/null; then ready=1; break; fi
  sleep 1
done
if [ -z "$ready" ]; then
  log "Redis did not start in time (see the lines above)"
  exit 1
fi
log "Redis is ready"

# ---- extra TeX Live packages (optional) ----
# The image has TeX Live's basic scheme only. TEXLIVE_PACKAGES, like
# "scheme-full" or "collection-latexextra biblatex", is installed with tlmgr
# in the background. They live in the container, so after an update they are
# installed again on the first start.
if [ -n "${TEXLIVE_PACKAGES:-}" ]; then
  (
    log "TeX Live: installing $TEXLIVE_PACKAGES (this can take a long time)"
    repo=()
    [ -n "${TEXLIVE_MIRROR:-}" ] && repo=(--repository "$TEXLIVE_MIRROR")
    # shellcheck disable=SC2086
    if tlmgr "${repo[@]}" install $TEXLIVE_PACKAGES 2>&1 | sed -u 's/^/[texlive] /'; then
      tlmgr path add >/dev/null 2>&1 || true
      log "TeX Live: done"
    else
      log "TeX Live: tlmgr failed (see the [texlive] lines above)"
    fi
  ) &
fi

/usr/local/lib/icestore/credentials.sh http://127.0.0.1/status &
exec /sbin/my_init "$@"
