#!/bin/bash
# Docspell all-in-one: makes secrets, writes each service's environment,
# prepares the database, then hands over to supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
GATEWAY_PORT=8080

. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# Blank settings (ZimaOS passes them as empty strings) keep the defaults.
for name in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$name"
done

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7810}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/docspell-etc" "$DATA/docspell-etc"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)

ensure_b64 SERVER_SECRET 32
mkdir -p "$DATA/docspell-etc"
cat > "$DATA/docspell-etc/docspell.conf" <<CONF
db_url = "jdbc:postgresql://127.0.0.1:5432/docspell"
db_user = "docspell"
db_pass = "${DB_PASSWORD}"
fts {
  enabled = true
  backend = "postgresql"
  postgresql.use-default-connection = true
}
docspell.server {
  base-url = "${PUBLIC_URL}"
  bind.address = "127.0.0.1"
  bind.port = 7880
  auth.server-secret = "b64:$(secret SERVER_SECRET)"
  backend.jdbc { url = \${db_url}, user = \${db_user}, password = \${db_pass} }
  backend.signup.mode = "${DOCSPELL_SIGNUP_MODE:-open}"
  backend.signup.new-invite-password = "${DOCSPELL_INVITE_PASSWORD:-}"
  full-text-search = \${fts}
}
docspell.joex {
  base-url = "http://127.0.0.1:7878"
  bind.address = "127.0.0.1"
  bind.port = 7878
  jdbc { url = \${db_url}, user = \${db_user}, password = \${db_pass} }
  full-text-search = \${fts}
}
CONF
chmod 644 "$DATA/docspell-etc/docspell.conf"

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = restserver ]; then
    mkdir -p "$d/etc/docspell"
    mountpoint -q "$d/etc/docspell" || mount --bind "$DATA/docspell-etc" "$d/etc/docspell" 2>/dev/null \
      || log "WARNING: could not bind $DATA/docspell-etc to $d/etc/docspell"
  fi
  if [ "$name" = joex ]; then
    mkdir -p "$d/etc/docspell"
    mountpoint -q "$d/etc/docspell" || mount --bind "$DATA/docspell-etc" "$d/etc/docspell" 2>/dev/null \
      || log "WARNING: could not bind $DATA/docspell-etc to $d/etc/docspell"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 7880 7878 5432 5432 6379 "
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
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

write_env restserver "$TZV" \
  "JAVA_OPTS=-Xmx512m"
printf '%s\n' '/opt/docspell-restserver/bin/docspell-restserver' '/etc/docspell/docspell.conf' > "$RUN/restserver.argv"

write_env joex "$TZV" \
  "JAVA_OPTS=-Xmx1g" \
  "HOME=/tmp"
printf '%s\n' '/opt/docspell-joex/bin/docspell-joex' '/etc/docspell/docspell.conf' > "$RUN/joex.argv"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

pg_setup /usr/lib/postgresql/16/bin
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
fi
pg_start_local
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='docspell'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE docspell LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE docspell PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='docspell'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE docspell OWNER docspell;"
pg_stop_local

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Sign up on the first visit: use the same name for the collective and the user."

log "starting PostgreSQL, restserver, joex and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
