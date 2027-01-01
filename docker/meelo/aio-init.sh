#!/bin/bash
# Meelo all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7831}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/meili" "$DATA/rabbitmq" "$DATA/../music" "$DATA/transcoder-cache" "$DATA/../music" "$DATA/config" "$DATA/../music" "$DATA/config" "$DATA/config"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret JWT_SIGNATURE 48
ensure_secret MEILI_KEY 32
ensure_secret RABBIT_PASSWORD 24
ensure_secret API_KEY 32
DB_PASSWORD=$(secret DB_PASSWORD)
JWT_SIGNATURE=$(secret JWT_SIGNATURE)
MEILI_KEY=$(secret MEILI_KEY)
RABBIT_PASSWORD=$(secret RABBIT_PASSWORD)
API_KEY=$(secret API_KEY)

mkdir -p "$DATA/config" "$DATA/meili" "$DATA/rabbitmq" "$DATA/transcoder-cache"
chown -R 100:101 "$DATA/rabbitmq" 2>/dev/null || true
# Meelo reads its library settings from settings.json. Without one the
# server and scanner don't start, so write one that reads the tags in the
# files (and falls back to Artist/Album/NN Title paths).
if [ ! -s "$DATA/config/settings.json" ]; then
  cat > "$DATA/config/settings.json" <<'JSON'
{
  "trackRegex": [
    "^([\\/\\\\]+.*)*[\\/\\\\]+(?P<AlbumArtist>.+)[\\/\\\\]+(?P<Album>.+)[\\/\\\\]+((?P<Disc>[0-9]+)-)?(?P<Index>[0-9]+)?[\\s.-]*(?P<Track>.+)\\..*$",
    "^([\\/\\\\]+.*)*[\\/\\\\]+(?P<Track>.+)\\..*$"
  ],
  "metadata": {
    "source": "embedded",
    "order": "preferred",
    "useExternalProviderGenres": true
  },
  "providers": {
    "musicbrainz": {},
    "wikipedia": {},
    "lrclib": {}
  },
  "compilations": {
    "useID3CompTag": true,
    "artists": []
  },
  "useEmbeddedThumbnails": true
}
JSON
  log "wrote a default settings.json"
fi

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = meili ]; then
    mkdir -p "$d/meili_data"
    mountpoint -q "$d/meili_data" || mount --bind "$DATA/meili" "$d/meili_data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/meili to $d/meili_data"
  fi
  if [ "$name" = mq ]; then
    mkdir -p "$d/var/lib/rabbitmq"
    mountpoint -q "$d/var/lib/rabbitmq" || mount --bind "$DATA/rabbitmq" "$d/var/lib/rabbitmq" 2>/dev/null \
      || log "WARNING: could not bind $DATA/rabbitmq to $d/var/lib/rabbitmq"
  fi
  if [ "$name" = transcoder ]; then
    mkdir -p "$d/data"
    mountpoint -q "$d/data" || mount --bind "$DATA/../music" "$d/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/../music to $d/data"
    mkdir -p "$d/cache"
    mountpoint -q "$d/cache" || mount --bind "$DATA/transcoder-cache" "$d/cache" 2>/dev/null \
      || log "WARNING: could not bind $DATA/transcoder-cache to $d/cache"
  fi
  if [ "$name" = server ]; then
    mkdir -p "$d/data"
    mountpoint -q "$d/data" || mount --bind "$DATA/../music" "$d/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/../music to $d/data"
    mkdir -p "$d/config"
    mountpoint -q "$d/config" || mount --bind "$DATA/config" "$d/config" 2>/dev/null \
      || log "WARNING: could not bind $DATA/config to $d/config"
  fi
  if [ "$name" = scanner ]; then
    mkdir -p "$d/data"
    mountpoint -q "$d/data" || mount --bind "$DATA/../music" "$d/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/../music to $d/data"
    mkdir -p "$d/config"
    mountpoint -q "$d/config" || mount --bind "$DATA/config" "$d/config" 2>/dev/null \
      || log "WARNING: could not bind $DATA/config to $d/config"
  fi
  if [ "$name" = matcher ]; then
    mkdir -p "$d/config"
    mountpoint -q "$d/config" || mount --bind "$DATA/config" "$d/config" 2>/dev/null \
      || log "WARNING: could not bind $DATA/config to $d/config"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3000 4000 5672 6789 7666 7700 8133 15672 25672 4369 5432 6379 "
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

write_env meili "$TZV" \
  "MEILI_ENV=production" \
  "MEILI_MASTER_KEY=${MEILI_KEY}" \
  "MEILI_LOG_LEVEL=WARN" \
  "MEILI_HTTP_ADDR=127.0.0.1:7700" \
  "MEILI_NO_ANALYTICS=true"

write_env mq "$TZV" \
  "RABBITMQ_DEFAULT_USER=meelo" \
  "RABBITMQ_DEFAULT_PASS=${RABBIT_PASSWORD}" \
  "RABBITMQ_NODENAME=rabbit@localhost"

write_env transcoder "$TZV" \
  "GOCODER_SAFE_PATH=/data" \
  "GOCODER_BIND=127.0.0.1:7666" \
  "PGUSER=meelo" \
  "PGPASSWORD=${DB_PASSWORD}" \
  "PGDATABASE=meelo" \
  "PGHOST=127.0.0.1" \
  "PGPORT=5432"

write_env server "$TZV" \
  "NODE_ENV=production" \
  "PORT=4000" \
  "INTERNAL_DATA_DIR=/data" \
  "INTERNAL_CONFIG_DIR=/config" \
  "JWT_SIGNATURE=${JWT_SIGNATURE}" \
  "MEILI_MASTER_KEY=${MEILI_KEY}" \
  "API_KEYS=${API_KEY}" \
  "TRANSCODER_URL=http://127.0.0.1:7666" \
  "MEILI_HOST=http://127.0.0.1:7700" \
  "RABBITMQ_URL=amqp://meelo:${RABBIT_PASSWORD}@127.0.0.1:5672" \
  "DATABASE_URL=postgresql://meelo:${DB_PASSWORD}@127.0.0.1:5432/meelo?schema=public" \
  "VERSION=v3.13.2"
pass_env server 'ENABLE_USER_REGISTRATION|ALLOW_ANONYMOUS|LASTFM_API_KEY|LASTFM_API_SECRET'
printf '%s\n' '/bin/sh' '-c' 'node_modules/.bin/prisma migrate deploy && exec node dist/src/main' > "$RUN/server.argv"

write_env scanner "$TZV" \
  "API_URL=http://127.0.0.1:4000" \
  "INTERNAL_DATA_DIR=/data" \
  "INTERNAL_CONFIG_DIR=/config" \
  "API_KEYS=${API_KEY}" \
  "VERSION=v3.13.2"

write_env matcher "$TZV" \
  "API_URL=http://127.0.0.1:4000" \
  "INTERNAL_CONFIG_DIR=/config" \
  "API_KEYS=${API_KEY}" \
  "RABBITMQ_URL=amqp://meelo:${RABBIT_PASSWORD}@127.0.0.1:5672" \
  "VERSION=v3.13.2"

write_env front "$TZV" \
  "PORT=3000" \
  "HOSTNAME=127.0.0.1" \
  "SSR_SERVER_URL=http://127.0.0.1:4000" \
  "SSR_SCANNER_URL=http://127.0.0.1:8133" \
  "SSR_MATCHER_URL=http://127.0.0.1:6789"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Make an account in the app; the first account is the admin."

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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='meelo'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE meelo LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE meelo PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='meelo'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE meelo OWNER meelo;"
pg_stop_local


log "starting PostgreSQL, meili, mq, transcoder, server, scanner, matcher, front and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
