#!/bin/bash
# bewCloud all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7802}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7802, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/radicale" "$DATA/radicale-config" "$DATA/files"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret JWT_SECRET 32
ensure_secret PASSWORD_SALT 32
ensure_secret MFA_KEY 32
ensure_secret MFA_SALT 32
DB_PASSWORD=$(secret DB_PASSWORD)
JWT_SECRET=$(secret JWT_SECRET)
PASSWORD_SALT=$(secret PASSWORD_SALT)
MFA_KEY=$(secret MFA_KEY)
MFA_SALT=$(secret MFA_SALT)

js_bool() { case "$(echo "${1:-}" | tr '[:upper:]' '[:lower:]')" in true|1|yes) echo true ;; *) echo false ;; esac; }
js_list() { printf '%s' "$1" | tr -d " '\"" | awk -F, '{for(i=1;i<=NF;i++) if($i!="") printf "%s\x27%s\x27", (n++?", ":""), $i}'; }
mkdir -p "$DATA/bewcloud-config" "$DATA/radicale-config"
# bewcloud.config.ts, rewritten on every start from the settings.
cat > "$DATA/bewcloud-config/bewcloud.config.ts" <<TS
import { Config, PartialDeep } from './lib/types.ts';
const config: PartialDeep<Config> = {
  auth: {
    baseUrl: '$PUBLIC_URL',
    allowSignups: $(js_bool "${ALLOW_SIGNUPS:-false}"),
    enableEmailVerification: false,
    enableForeverSignup: true,
    enableMultiFactor: $(js_bool "${ENABLE_MULTI_FACTOR:-false}"),
  },
  files: {
    rootPath: 'data-files',
    allowPublicSharing: $(js_bool "${ALLOW_PUBLIC_SHARING:-false}"),
    maxUploadSizeInMegabytes: ${MAX_UPLOAD_SIZE_MB:-100},
  },
  core: {
    enabledApps: [$(js_list "${ENABLED_APPS:-dashboard,files,news,notes,photos,expenses,contacts,calendar}")],
  },
  visuals: {
    title: '$(printf '%s' "${SITE_TITLE:-bewCloud}" | tr -d "'\\\\")',
  },
  contacts: { enableCardDavServer: true, cardDavUrl: 'http://127.0.0.1:5232' },
  calendar: { enableCalDavServer: true, calDavUrl: 'http://127.0.0.1:5232' },
};
export default config;
TS
cat > "$DATA/radicale-config/config" <<CFG
[server]
hosts = 127.0.0.1:5232
[auth]
type = http_x_remote_user
[storage]
filesystem_folder = /data/collections
CFG
chmod 644 "$DATA/bewcloud-config/bewcloud.config.ts" "$DATA/radicale-config/config"

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = radicale ]; then
    mkdir -p "$d/data"
    mountpoint -q "$d/data" || mount --bind "$DATA/radicale" "$d/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/radicale to $d/data"
    own=$(awk -F: -v u='radicale' '$1==u||$3==u{print $3":"$4; exit}' "$d/etc/passwd" 2>/dev/null || true)
    [ -n "$own" ] && chown -R "$own" "$DATA/radicale" 2>/dev/null || true
    mkdir -p "$d/config"
    mountpoint -q "$d/config" || mount --bind "$DATA/radicale-config" "$d/config" 2>/dev/null \
      || log "WARNING: could not bind $DATA/radicale-config to $d/config"
  fi
  if [ "$name" = bewcloud ]; then
    mkdir -p "$d/app/data-files"
    mountpoint -q "$d/app/data-files" || mount --bind "$DATA/files" "$d/app/data-files" 2>/dev/null \
      || log "WARNING: could not bind $DATA/files to $d/app/data-files"
    own=$(awk -F: -v u='deno' '$1==u||$3==u{print $3":"$4; exit}' "$d/etc/passwd" 2>/dev/null || true)
    [ -n "$own" ] && chown -R "$own" "$DATA/files" 2>/dev/null || true
    cp "$DATA/bewcloud-config/bewcloud.config.ts" "$d/app/bewcloud.config.ts"
    chmod 644 "$d/app/bewcloud.config.ts"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 8000 5232 5432 6379 "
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

write_env radicale "$TZV"

write_env bewcloud "$TZV" \
  "PORT=8000" \
  "POSTGRESQL_HOST=127.0.0.1" \
  "POSTGRESQL_USER=bewcloud" \
  "POSTGRESQL_PASSWORD=${DB_PASSWORD}" \
  "POSTGRESQL_DBNAME=bewcloud" \
  "POSTGRESQL_PORT=5432" \
  "JWT_SECRET=${JWT_SECRET}" \
  "PASSWORD_SALT=${PASSWORD_SALT}" \
  "MFA_KEY=${MFA_KEY}" \
  "MFA_SALT=${MFA_SALT}"
pass_env bewcloud 'OIDC_CLIENT_[A-Z_]+|SMTP_[A-Z_]+'
printf '%s\n' 'sh' '-c' 'deno task migrate-db && exec deno task preview' > "$RUN/bewcloud.argv"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Sign up on the first visit; the first account is the admin."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

pg_setup /usr/lib/postgresql/18/bin
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
fi
pg_start_local
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='bewcloud'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE bewcloud LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE bewcloud PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='bewcloud'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE bewcloud OWNER bewcloud;"
pg_stop_local

log "starting PostgreSQL, radicale, bewcloud and the gateway"
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
