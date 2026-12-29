#!/bin/bash
# Temps all-in-one: makes this install's passwords, writes each service's
# environment, gives Temps the Docker socket, then hands over to supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
DOCKER_SOCK=${AIO_DOCKER_SOCK:-/var/run/docker.sock}
GATEWAY_PORT=8080

. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# Blank settings (ZimaOS passes them as empty strings) keep the defaults.
for name in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$name"
done

# The console follows the browser's address, so this is only the address
# shown in the CREDENTIALS box. The published port of the console is 8544.
PUBLIC_URL=${PUBLIC_URL:-http://localhost:8544}
PUBLIC_URL=${PUBLIC_URL%/}

STATE=$DATA/state
mkdir -p "$STATE/overrides" "$DATA/postgres" "$DATA/clickhouse" "$DATA/temps"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

# Passwords go into connection URLs, so they are hex only (upstream's rule:
# A-Z, a-z, 0-9, _ and -).
ensure_secret DB_PASSWORD 24
ensure_secret CLICKHOUSE_PASSWORD 24
# Temps wants an upper and a lower case letter, a digit and a symbol.
ensure_secret ADMIN_PASSWORD 12 "Ts1-"
DB_PASSWORD=$(secret DB_PASSWORD)
CLICKHOUSE_PASSWORD=$(secret CLICKHOUSE_PASSWORD)
ADMIN_PASSWORD=${ADMIN_PASSWORD:-$(secret ADMIN_PASSWORD)}
ADMIN_EMAIL=${ADMIN_EMAIL:-CHANGEME@example.com}

if [ ! -S "$DOCKER_SOCK" ]; then
  log "WARNING: $DOCKER_SOCK is missing. Temps needs the Docker socket to build and run your apps;"
  log "WARNING: keep the /var/run/docker.sock volume of this app."
fi

# The first admin is made from this file when Temps has no users yet. It is
# written on every start, so a changed ADMIN_PASSWORD is picked up by a
# fresh install; after that, change the password inside Temps.
ADMIN_FILE=$DATA/temps/.icestore-admin-password
(umask 077; printf '%s\n' "$ADMIN_PASSWORD" > "$ADMIN_FILE")

if ! grep -q ' clickhouse' "$HOSTS" 2>/dev/null; then
  echo "127.0.0.1 postgres clickhouse temps-postgres temps-clickhouse" >> "$HOSTS"
fi

chroot_extra() {
  local d=$1 name=$2
  case $name in
    postgres)
      mkdir -p "$d/var/lib/postgresql/data"
      mountpoint -q "$d/var/lib/postgresql/data" || mount --bind "$DATA/postgres" "$d/var/lib/postgresql/data" 2>/dev/null \
        || log "WARNING: could not bind $DATA/postgres into the postgres chroot"
      ;;
    clickhouse)
      # Its own entrypoint gives the folder to the clickhouse user.
      mkdir -p "$d/var/lib/clickhouse"
      mountpoint -q "$d/var/lib/clickhouse" || mount --bind "$DATA/clickhouse" "$d/var/lib/clickhouse" 2>/dev/null \
        || log "WARNING: could not bind $DATA/clickhouse into the clickhouse chroot"
      ;;
    temps)
      mkdir -p "$d/app/data" "$d/run"
      mountpoint -q "$d/app/data" || mount --bind "$DATA/temps" "$d/app/data" 2>/dev/null \
        || log "WARNING: could not bind $DATA/temps into the temps chroot"
      # The image's /var/run is a link to /run, so the socket goes in $d/run
      # (writing through $d/var/run would follow the link out of the chroot).
      if [ -S "$DOCKER_SOCK" ]; then
        [ -e "$d/run/docker.sock" ] || : > "$d/run/docker.sock"
        mountpoint -q "$d/run/docker.sock" || mount --bind "$DOCKER_SOCK" "$d/run/docker.sock" 2>/dev/null \
          || log "WARNING: could not bind the Docker socket into the temps chroot"
      fi
      ;;
  esac
  return 0
}
prep_chroots

# The gateway also listens on the PUBLIC_URL port, so that address works from
# inside the container too, unless a service here already uses it.
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}
PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3000 3443 5432 8123 9000 9100 9109 "
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != "$GATEWAY_PORT" ]; then
  case "$INTERNAL_PORTS" in
    *" $PUBLIC_PORT "*) ;;
    *) EXTRA_LISTEN="listen $PUBLIC_PORT;" ;;
  esac
fi
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" "$NGINX_TPL" > "$NGINX_OUT"

mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
# pass_env <service> <regex>: copy container variables whose NAME matches the
# regex into that service's env file. Blank values were unset above, so an
# empty box in the app settings means "use the default".
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

# Upstream's "postgres" service (TimescaleDB, PostgreSQL 18).
write_env postgres "$TZV" \
  "POSTGRES_USER=temps" \
  "POSTGRES_PASSWORD=${DB_PASSWORD}" \
  "POSTGRES_DB=temps" \
  "PGDATA=/var/lib/postgresql/data/pgdata" \
  "TIMESCALEDB_TELEMETRY=off" \
  "TS_TUNE_MAX_CONNS=100"
printf '%s\n' 'docker-entrypoint.sh' 'postgres' '-c' 'listen_addresses=127.0.0.1' > "$RUN/postgres.argv"

# Upstream's "clickhouse" service.
write_env clickhouse "$TZV" \
  "CLICKHOUSE_DB=temps" \
  "CLICKHOUSE_USER=temps" \
  "CLICKHOUSE_PASSWORD=${CLICKHOUSE_PASSWORD}"

# Temps' own default log filter, plus one line: the egress recording proxy
# wants to listen on the Docker bridge's address on the host, which a
# container can't, and would log that every five seconds. Deployments work
# without it.
LV=${TEMPS_LOG_LEVEL:-info}
LOG_FILTER="temps=$LV,temps_workload_egress=error,pingora=warn,sqlx=warn,sqlx::postgres::notice=error,sea_orm=warn,sea_orm_migration=warn,h2=warn,tower=warn,hyper=warn,reqwest=warn,rustls=warn,tungstenite=warn"

# Upstream's "temps" service. Its proxy for your apps listens on 3000 and
# 3443 (published by the compose file); the console stays on localhost
# behind the gateway on 8080.
write_env temps "$TZV" \
  "HOME=/root" \
  "TEMPS_EXECUTION_ENV=docker" \
  "TEMPS_NETWORK_NAME=temps-docker-workloads" \
  "TEMPS_DATABASE_URL=postgresql://temps:${DB_PASSWORD}@127.0.0.1:5432/temps" \
  "TEMPS_ADDRESS=0.0.0.0:3000" \
  "TEMPS_TLS_ADDRESS=0.0.0.0:3443" \
  "TEMPS_CONSOLE_ADDRESS=127.0.0.1:9000" \
  "TEMPS_DATA_DIR=/app/data" \
  "TEMPS_ADMIN_EMAIL=${ADMIN_EMAIL}" \
  "TEMPS_ADMIN_PASSWORD_FILE=/app/data/.icestore-admin-password" \
  "TEMPS_CLICKHOUSE_URL=http://127.0.0.1:8123" \
  "TEMPS_CLICKHOUSE_DATABASE=temps" \
  "TEMPS_CLICKHOUSE_USER=temps" \
  "TEMPS_CLICKHOUSE_PASSWORD=${CLICKHOUSE_PASSWORD}" \
  "TEMPS_LOG_LEVEL=${TEMPS_LOG_LEVEL:-info}" \
  "RUST_LOG=${RUST_LOG:-$LOG_FILTER}" \
  "TEMPS_DISABLE_HTTPS_REDIRECT=${TEMPS_DISABLE_HTTPS_REDIRECT:-true}" \
  "TEMPS_DISABLE_SELF_UPDATE=true"
# The optional settings in the README reach Temps under their own names.
# Updates come from the IceStore image, so the console's "Update now" stays
# off.
pass_env temps 'TEMPS_(ADMIN_ALLOWED_HOSTS|SCREENSHOT_PROVIDER|CLOUD_ENROLLMENT_CODE)'
echo "0:0" > "$RUN/temps.user"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add EMAIL "$ADMIN_EMAIL"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "This admin is made on the first start. Change the password inside Temps afterwards; this box then still shows the first one."
cred_note "Your deployed apps answer on port 8545 (http) and 8546 (https)."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

# The env files above are private; the services themselves write files other
# users must read (ClickHouse's entrypoint writes users.d/default-user.xml as
# root for the clickhouse user), so they start with the usual umask.
umask 022
log "starting postgres, clickhouse, temps and the gateway"
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
