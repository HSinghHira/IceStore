#!/bin/bash
# First thing that runs in the container. Makes secrets, writes each service's
# environment, prepares the database, then hands over to supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
META=${AIO_META:-/opt/meta}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
GATEWAY_PORT=8080

# Shared IceStore helpers (docker/_common/lib.sh): log, ensure_secret, secret,
# cred_add, prep_chroots, pg_*.
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ---- public address (CORS_ORIGIN upstream) ----
# PatchMon refuses every request whose Host is not loopback or in CORS_ORIGIN
# ("Host not allowed"), and agents report to this address, so it must be the
# one people open. The compose file ships http://[ZIMAOS-IP-ADDRESS]:7323 so
# people see they must put their IP there. Until they do, run on localhost (so
# everything starts) and show the "set PUBLIC_URL" note to every other
# address (below).
PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7323}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings"
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}
hostport=${hostport%%/*}
host=${hostport%:*}
log "PatchMon address (CORS_ORIGIN): $PUBLIC_URL"

# Extra addresses (a domain behind a reverse proxy, a second IP) can be added
# with CORS_ORIGIN, comma-separated; PUBLIC_URL always comes first.
CORS=$PUBLIC_URL
[ -n "${CORS_ORIGIN:-}" ] && CORS="$CORS,$CORS_ORIGIN"

# ---- one folder per stateful service under /data ----
#   postgres/       the database (hosts, packages, users, settings, reports)
#   redis/          job queues and agent presence
#   patchmon/ssh/   SSH host keys pinned by the web terminal
STATE=$DATA/state
mkdir -p "$STATE/overrides" "$DATA/postgres" "$DATA/redis" "$DATA/patchmon/ssh"
chmod 700 "$DATA/patchmon/ssh"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

# PG_PASSWORD: postgres superuser. PATCHMON_DB_PASSWORD: the "patchmon_user" role.
# JWT_SECRET and SESSION_SECRET sign sign-ins; AI_ENCRYPTION_KEY encrypts the
# stored AI, SSH and RDP credentials, so changing it makes those unreadable.
# All are made once and kept with the data.
ensure_secret PG_PASSWORD 16
ensure_secret PATCHMON_DB_PASSWORD 16
ensure_secret JWT_SECRET 64
ensure_secret SESSION_SECRET 64
ensure_secret AI_ENCRYPTION_KEY 64
PG_PASSWORD=$(secret PG_PASSWORD)
PATCHMON_DB_PASSWORD=$(secret PATCHMON_DB_PASSWORD)
JWT_SECRET=$(secret JWT_SECRET)
SESSION_SECRET=$(secret SESSION_SECRET)
AI_ENCRYPTION_KEY=$(secret AI_ENCRYPTION_KEY)

# ---- hostnames from upstream's docker-compose, all pointed at 127.0.0.1 ----
if ! grep -q 'patchmon-server' "$HOSTS"; then
  echo "127.0.0.1 database redis guacd server patchmon-server" >> "$HOSTS"
fi

# ---- chroot services: the generic part is prep_chroots (lib.sh) ----
# guacd keeps nothing; it only needs the shared /proc, /dev and /tmp.
chroot_extra() {
  local d=$1 name=$2
  : "$d" "$name"
  return 0
}
prep_chroots

# ---- gateway: also listen on the PUBLIC_URL port, so services that call
# ---- PUBLIC_URL from inside the container reach the gateway ----
PUBLIC_PORT=""
[[ $hostport == *:* ]] && PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3000 4822 5432 6060 6379 8080 "
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != "$GATEWAY_PORT" ]; then
  case "$INTERNAL_PORTS" in
    *" $PUBLIC_PORT "*) log "PUBLIC_URL port $PUBLIC_PORT is used inside the container; internal calls to $PUBLIC_URL may fail" ;;
    *) EXTRA_LISTEN="listen $PUBLIC_PORT;"
       log "also listening on $PUBLIC_PORT inside the container so services can reach $PUBLIC_URL" ;;
  esac
fi

# While PUBLIC_URL says localhost, PatchMon answers "Host not allowed" to every
# other device. Then anyone opening it from another address gets a short note
# saying what to set instead. Requests to localhost/127.0.0.1 (the box itself
# and the healthcheck) still go through.
GUARD_FILE=$(dirname "$NGINX_OUT")/aio-guard.conf
case $host in
  localhost|127.0.0.1)
    log "PUBLIC_URL uses localhost, so PatchMon only answers on this server; set it to http://[ZIMAOS-IP-ADDRESS]:7323 with your IP"
    cat > "$GUARD_FILE" <<'GUARD'
if ($host !~* "^(localhost|127\.0\.0\.1)$") {
    return 503 "PatchMon is not set up for this address yet.\n\nPUBLIC_URL still has no ZimaOS IP in it, so PatchMon would refuse this address and your agents could not report in.\n\nOpen the PatchMon app settings in ZimaOS, set PUBLIC_URL to http://$host:7323 and save. After the app restarts, open http://$host:7323 again.\n";
}
GUARD
    ;;
  *) : > "$GUARD_FILE" ;;
esac
sed_escape() { printf '%s' "$1" | sed -e 's/[\/&]/\\&/g'; }
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" \
    -e "s/@GUARD_FILE@/$(sed_escape "$GUARD_FILE")/g" \
    "$NGINX_TPL" > "$NGINX_OUT"

# ---- one env file per service: /run/aio/<service>.env ----
mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

# From upstream's docker/env.example and docker-compose.yml, with every
# service on 127.0.0.1. ENV_FILE points at a file that does not exist, so a
# stray .env never overrides these. POD_ID is fixed like upstream's hostname,
# so agent presence survives an update.
write_env patchmon "$TZV" \
  "PORT=3000" \
  "APP_ENV=production" \
  "ENV_FILE=/run/aio/patchmon.dotenv" \
  "POD_ID=patchmon-server" \
  "CORS_ORIGIN=$CORS" \
  "DATABASE_URL=postgresql://patchmon_user:${PATCHMON_DB_PASSWORD}@127.0.0.1:5432/patchmon_db" \
  "REDIS_HOST=127.0.0.1" \
  "REDIS_PORT=6379" \
  "REDIS_DB=0" \
  "JWT_SECRET=$JWT_SECRET" \
  "SESSION_SECRET=$SESSION_SECRET" \
  "AI_ENCRYPTION_KEY=$AI_ENCRYPTION_KEY" \
  "GUACD_ADDRESS=127.0.0.1:4822" \
  "PATCHMON_SSH_KNOWN_HOSTS=$DATA/patchmon/ssh/known_hosts"

write_env guacd "$TZV" \
  "LOG_LEVEL=${GUACD_LOG_LEVEL:-info}"

# ---- settings: the README variables: list (Apps/patchmon/) ----
# PatchMon reads these itself; blank ones are skipped, so they mean "default".
# Most of them can also be changed in PatchMon's Settings page; a value set
# here wins over the one saved there.
pass_env patchmon 'ENABLE_HSTS|TRUST_PROXY|TRUSTED_PROXY_RANGES|ENABLE_LOGGING|LOG_LEVEL|GOMEMLIMIT'
pass_env patchmon 'MAX_LOGIN_ATTEMPTS|LOCKOUT_DURATION_MINUTES|SESSION_INACTIVITY_TIMEOUT_MINUTES|TFA_MAX_REMEMBER_SESSIONS'
pass_env patchmon 'AUTH_BROWSER_SESSION_COOKIES|JWT_EXPIRES_IN|MAX_TFA_ATTEMPTS|TFA_LOCKOUT_DURATION_MINUTES|TFA_REMEMBER_ME_EXPIRES_IN'
pass_env patchmon 'PASSWORD_(MIN_LENGTH|REQUIRE_UPPERCASE|REQUIRE_LOWERCASE|REQUIRE_NUMBER|REQUIRE_SPECIAL)'
pass_env patchmon '(JSON|AGENT_UPDATE|COMPLIANCE|AGENT_PING)_BODY_LIMIT|DB_CONNECTION_LIMIT|DB_CONNECT_TIMEOUT|DB_TRANSACTION_LONG_TIMEOUT'
pass_env patchmon '(AUTH_|AGENT_|PASSWORD_)?RATE_LIMIT_(WINDOW_MS|MAX)|DEFAULT_USER_ROLE'
pass_env patchmon 'OIDC_(ENABLED|ISSUER_URL|CLIENT_ID|CLIENT_SECRET|REDIRECT_URI|SCOPES|AUTO_CREATE_USERS|DEFAULT_ROLE|DISABLE_LOCAL_AUTH|BUTTON_TEXT|SESSION_TTL|POST_LOGOUT_URI|SYNC_ROLES|ADMIN_GROUP|SUPERADMIN_GROUP|HOST_MANAGER_GROUP|READONLY_GROUP|USER_GROUP|ENFORCE_HTTPS|TRUST_UNVERIFIED_EMAIL)'
pass_env patchmon 'FRONTEND_URL|PATCH_RUN_STALL_TIMEOUT_MIN|AGENT_REPORTS_RETENTION_DAYS'

# Files in /data/state/overrides/<service>.env are appended last, so users can
# change any service setting without rebuilding the image.
for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

# ---- CREDENTIALS banner, printed on every boot once the app answers ----
cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "On first visit PatchMon asks you to create the admin account."
cred_note "Then set Settings -> Server URL to $(cred_url "$PUBLIC_URL") so new agents report to this server."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

# ---- built-in data folders and first-start database ----
pg_setup /usr/lib/postgresql/17/bin
chown redis:redis "$DATA/redis"

if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums

  pg_start_local
  pg_psql \
    -c "CREATE ROLE patchmon_user LOGIN PASSWORD '${PATCHMON_DB_PASSWORD}';" \
    -c "CREATE DATABASE patchmon_db OWNER patchmon_user;"
  pg_stop_local
  log "first start: database ready"
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
