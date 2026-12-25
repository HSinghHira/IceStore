#!/bin/bash
# Postiz all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7796}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7796, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/redis" "$DATA/temporal" "$DATA/uploads" "$DATA/config"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret JWT_SECRET 48
DB_PASSWORD=$(secret DB_PASSWORD)
JWT_SECRET=$(secret JWT_SECRET)

case $PUBLIC_URL in
  https://*) NOT_SECURED_V=false ;;
  *) NOT_SECURED_V=true ;;
esac

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = temporal ]; then
    mkdir -p "$d/tdata"
    mountpoint -q "$d/tdata" || mount --bind "$DATA/temporal" "$d/tdata" 2>/dev/null \
      || log "WARNING: could not bind $DATA/temporal to $d/tdata"
    own=$(awk -F: -v u='temporal' '$1==u||$3==u{print $3":"$4; exit}' "$d/etc/passwd" 2>/dev/null || true)
    [ -n "$own" ] && chown -R "$own" "$DATA/temporal" 2>/dev/null || true
  fi
  if [ "$name" = postiz ]; then
    mkdir -p "$d/uploads"
    mountpoint -q "$d/uploads" || mount --bind "$DATA/uploads" "$d/uploads" 2>/dev/null \
      || log "WARNING: could not bind $DATA/uploads to $d/uploads"
    mkdir -p "$d/config"
    mountpoint -q "$d/config" || mount --bind "$DATA/config" "$d/config" 2>/dev/null \
      || log "WARNING: could not bind $DATA/config to $d/config"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 5000 3000 4200 7233 5432 6379 "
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

write_env temporal "$TZV"
printf '%s\n' 'temporal' 'server' 'start-dev' '--ip' '127.0.0.1' '--port' '7233' '--headless' '--db-filename' '/tdata/temporal.db' '--namespace' 'default' '--log-level' 'warn' > "$RUN/temporal.argv"

write_env postiz "$TZV" \
  "MAIN_URL=${PUBLIC_URL}" \
  "FRONTEND_URL=${PUBLIC_URL}" \
  "NEXT_PUBLIC_BACKEND_URL=${PUBLIC_URL}/api" \
  "BACKEND_INTERNAL_URL=http://127.0.0.1:3000" \
  "JWT_SECRET=${JWT_SECRET}" \
  "DATABASE_URL=postgresql://postiz:${DB_PASSWORD}@127.0.0.1:5432/postiz" \
  "REDIS_URL=redis://127.0.0.1:6379" \
  "TEMPORAL_ADDRESS=127.0.0.1:7233" \
  "IS_GENERAL=true" \
  "DISABLE_REGISTRATION=${DISABLE_REGISTRATION:-false}" \
  "RUN_CRON=true" \
  "STORAGE_PROVIDER=local" \
  "UPLOAD_DIRECTORY=/uploads" \
  "NEXT_PUBLIC_UPLOAD_DIRECTORY=/uploads" \
  "NOT_SECURED=${NOT_SECURED_V}" \
  "MASTODON_URL=${MASTODON_URL:-https://mastodon.social}" \
  "NX_ADD_PLUGINS=false"
pass_env postiz 'OPENAI_API_KEY|X_API_[A-Z]+|LINKEDIN_[A-Z_]+|REDDIT_[A-Z_]+|FACEBOOK_[A-Z_]+|THREADS_[A-Z_]+|YOUTUBE_[A-Z_]+|TIKTOK_[A-Z_]+|PINTEREST_[A-Z_]+|DISCORD_[A-Z_]+|SLACK_[A-Z_]+|MASTODON_CLIENT_[A-Z_]+|GITHUB_CLIENT_[A-Z_]+|EMAIL_[A-Z_]+|DRIBBBLE_[A-Z_]+|BEEHIIVE_[A-Z_]+|TELEGRAM_[A-Z_]+|LEMMY_[A-Z_]+|NEXT_PUBLIC_POLOTNO|API_LIMIT'
printf '%s\n' 'sh' '-c' 'nginx -s quit 2>/dev/null; sleep 1; nginx || exit 1; pm2 delete all >/dev/null 2>&1 || true; node_modules/.bin/prisma db push --skip-generate --schema ./libraries/nestjs-libraries/src/database/prisma/schema.prisma || exit 1; pnpm run --parallel pm2 && exec pm2 logs --raw' > "$RUN/postiz.argv"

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

pg_setup /usr/lib/postgresql/17/bin
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
fi
pg_start_local
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='postiz'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE postiz LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE postiz PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='postiz'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE postiz OWNER postiz;"
pg_stop_local

chown redis:redis "$DATA/redis"

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Make your account on the first visit."

log "starting PostgreSQL, Redis, temporal, postiz and the gateway"
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
