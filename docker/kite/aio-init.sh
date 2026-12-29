#!/bin/bash
# First thing that runs in the container. Makes secrets, writes each
# service's environment, makes the database, then hands over to supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
META=${AIO_META:-/opt/meta}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
KITE_TOML_DEFAULT=${AIO_KITE_TOML:-/usr/local/share/kite/kite.toml}
GATEWAY_PORT=8080

# Shared IceStore helpers (docker/_common/lib.sh): log, ensure_secret, secret,
# cred_add, prep_chroots, pg_*.
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ---- public address ----
# Kite signs people in with Discord, and Discord only sends them back to a
# redirect address registered in the Discord Developer Portal, so this must
# be the address people really open.
PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:8425}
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
SECURE_COOKIES=false
case $PUBLIC_URL in https://*) SECURE_COOKIES=true ;; esac

# ---- Discord application (required) ----
DISCORD_ID=${KITE_DISCORD__CLIENT_ID:-}
DISCORD_SECRET=${KITE_DISCORD__CLIENT_SECRET:-}
# CHANGEME is the placeholder IceDash asks the person to fill in.
case $DISCORD_ID in CHANGEME|CHANGE_ME) DISCORD_ID= ;; esac
case $DISCORD_SECRET in CHANGEME|CHANGE_ME) DISCORD_SECRET= ;; esac
DISCORD_READY=1
if [ -z "$DISCORD_ID" ] || [ -z "$DISCORD_SECRET" ]; then
  DISCORD_READY=0
  log "KITE_DISCORD__CLIENT_ID and KITE_DISCORD__CLIENT_SECRET are not set yet: Kite waits until you add them in the app settings"
fi

# ---- one folder per stateful service under /data ----
STATE=$DATA/state
mkdir -p "$STATE/overrides" "$DATA/postgres" "$DATA/silo" "$DATA/kite"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

# Kite's settings file, copied once so edits are kept.
if [ ! -f "$DATA/kite/kite.toml" ] && [ -f "$KITE_TOML_DEFAULT" ]; then
  cp "$KITE_TOML_DEFAULT" "$DATA/kite/kite.toml"
  log "wrote $DATA/kite/kite.toml (Kite's limits for this server; edit it and restart to change them)"
fi
[ -f "$DATA/kite/kite.toml" ] || : > "$DATA/kite/kite.toml"

# ---- secrets: made once, kept in /data/state/secrets.env forever ----
# TOKEN_KEY encrypts the bot tokens in the database (AES-256, hex): never
# change it, or Kite can't read the saved tokens. DB_PASSWORD and S3_SECRET
# are the logins of the built-in PostgreSQL and Silo.
ensure_secret TOKEN_KEY 32
ensure_secret DB_PASSWORD 24
ensure_secret S3_SECRET 20
DB_PASSWORD=$(secret DB_PASSWORD)
S3_KEY=kite
S3_SECRET=$(secret S3_SECRET)

# ---- hostnames from upstream's docker-compose, all pointed at 127.0.0.1 ----
if ! grep -q ' postgres minio kite' "$HOSTS"; then
  echo "127.0.0.1 postgres minio kite" >> "$HOSTS"
fi

# ---- chroot services ----
# Kite reads kite.toml from its working folder (/root), so the copy in /data
# is bound over it.
chroot_extra() {
  local d=$1 name=$2
  if [ "$name" = kite ]; then
    mkdir -p "$d/root"
    [ -e "$d/root/kite.toml" ] || : > "$d/root/kite.toml"
    mountpoint -q "$d/root/kite.toml" || mount --bind "$DATA/kite/kite.toml" "$d/root/kite.toml" 2>/dev/null \
      || log "WARNING: could not bind $DATA/kite/kite.toml to $d/root/kite.toml"
  fi
  return 0
}
prep_chroots

# ---- gateway ----
# Also listen on the PUBLIC_URL port inside the container.
PUBLIC_PORT=""
[[ $hostport == *:* ]] && PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 5432 8081 9000 9001 "
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != "$GATEWAY_PORT" ]; then
  case "$INTERNAL_PORTS" in
    *" $PUBLIC_PORT "*) log "PUBLIC_URL port $PUBLIC_PORT is used inside the container; internal calls to $PUBLIC_URL may fail" ;;
    *) EXTRA_LISTEN="listen $PUBLIC_PORT;" ;;
  esac
fi
# PUBLIC_URL still on localhost: anyone on another address gets a note
# instead of a Discord sign-in that sends them to localhost.
GUARD_FILE=$(dirname "$NGINX_OUT")/aio-guard.conf
case $host in
  localhost|127.0.0.1)
    cat > "$GUARD_FILE" <<'EOF'
if ($host !~* "^(localhost|127\.0\.0\.1)$") {
    return 503 "Kite is not set up for this address yet.\n\nOpen the Kite app settings in ZimaOS, set PUBLIC_URL to http://$host:8425 and save.\n";
}
EOF
    ;;
  *) : > "$GUARD_FILE" ;;
esac
sed_escape() { printf '%s' "$1" | sed -e 's/[\/&]/\\&/g'; }
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" \
    -e "s/@GUARD_FILE@/$(sed_escape "$GUARD_FILE")/g" \
    -e "s/@PUBLIC_URL@/$(sed_escape "$PUBLIC_URL")/g" \
    "$NGINX_TPL" > "$NGINX_OUT"

# ---- one env file per service: /run/aio/<service>.env ----
mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

write_env silo "$TZV" \
  "MINIO_ROOT_USER=$S3_KEY" \
  "MINIO_ROOT_PASSWORD=$S3_SECRET" \
  "MINIO_BROWSER=off"

# Read by run-svc.sh: Kite only starts once the Discord login is set.
write_env setup "DISCORD_READY=$DISCORD_READY"

# From upstream's README docker-compose: one server for the API, the bots and
# the web app (on 8081 behind the gateway), the built-in PostgreSQL and Silo.
write_env kite "$TZV" \
  "KITE_API__HOST=127.0.0.1" \
  "KITE_API__PORT=8081" \
  "KITE_API__PUBLIC_BASE_URL=$PUBLIC_URL" \
  "KITE_API__SECURE_COOKIES=${KITE_API__SECURE_COOKIES:-$SECURE_COOKIES}" \
  "KITE_APP__PUBLIC_BASE_URL=$PUBLIC_URL" \
  "KITE_DATABASE__POSTGRES__HOST=127.0.0.1" \
  "KITE_DATABASE__POSTGRES__PORT=5432" \
  "KITE_DATABASE__POSTGRES__USER=kite" \
  "KITE_DATABASE__POSTGRES__PASSWORD=$DB_PASSWORD" \
  "KITE_DATABASE__POSTGRES__DB_NAME=kite" \
  "KITE_DATABASE__S3__ENDPOINT=127.0.0.1:9000" \
  "KITE_DATABASE__S3__ACCESS_KEY_ID=$S3_KEY" \
  "KITE_DATABASE__S3__SECRET_ACCESS_KEY=$S3_SECRET" \
  "KITE_DATABASE__S3__SECURE=false" \
  "KITE_ENCRYPTION__TOKEN_ENCRYPTION_KEY=$(secret TOKEN_KEY)"

# ---- settings: the compose file and the README variables: list ----
# Kite reads every KITE_SECTION__KEY variable itself (the Discord login,
# KITE_OPENAI__API_KEY, KITE_ENGINE__..., KITE_APP__ADMIN_USER_IDS, ...).
# Blank ones are skipped, so they mean "default".
pass_env kite 'KITE_[A-Z0-9_]+'

# Files in /data/state/overrides/<service>.env are appended last, so users can
# change any service setting without rebuilding the image.
for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

# ---- CREDENTIALS banner, printed on every boot once the gateway answers ----
cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "DISCORD REDIRECTS" "$(cred_url "$PUBLIC_URL")/v1/auth/login/callback and $(cred_url "$PUBLIC_URL")/v1/auth/install/callback"
if [ "$DISCORD_READY" = 1 ]; then
  cred_note "Sign in with Discord. Both redirect addresses above must be listed under OAuth2 in your Discord application."
else
  cred_note "Kite waits for your Discord application: set KITE_DISCORD__CLIENT_ID and KITE_DISCORD__CLIENT_SECRET in the app settings and save."
fi

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

# ---- PostgreSQL: the kite role and database, made once ----
pg_setup /usr/lib/postgresql/18/bin
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
fi
pg_start_local
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='kite'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE kite LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE kite PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='kite'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE kite OWNER kite;"
pg_stop_local

log "starting PostgreSQL, Silo, Kite and the gateway"
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
