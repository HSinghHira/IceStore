#!/bin/bash
# ArchivesSpace all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7837}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7837, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/mysql" "$DATA/solr" "$DATA/aspace" "$DATA/aspace"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret MYSQL_ROOT_PASSWORD 16
ensure_secret AS_DB_PASSWORD 16
ensure_secret COOKIE_SECRET 32
ensure_secret PUBLIC_COOKIE_SECRET 32
ensure_secret PUBLIC_USER_SECRET 32
ensure_secret SEARCH_USER_SECRET 32
ensure_secret STAFF_USER_SECRET 32
ensure_secret ADMIN_PASSWORD 12
MYSQL_ROOT_PASSWORD=$(secret MYSQL_ROOT_PASSWORD)
AS_DB_PASSWORD=$(secret AS_DB_PASSWORD)
COOKIE_SECRET=$(secret COOKIE_SECRET)
PUBLIC_COOKIE_SECRET=$(secret PUBLIC_COOKIE_SECRET)
PUBLIC_USER_SECRET=$(secret PUBLIC_USER_SECRET)
SEARCH_USER_SECRET=$(secret SEARCH_USER_SECRET)
STAFF_USER_SECRET=$(secret STAFF_USER_SECRET)
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)

mkdir -p "$DATA/mysql" "$DATA/solr" "$DATA/aspace"
[ "${AIO_DRY_RUN:-}" = 1 ] || chown -R 1000:1000 "$DATA/aspace"
[ "${AIO_DRY_RUN:-}" = 1 ] || chown -R 8983:8983 "$DATA/solr"

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = mysql ]; then
    mkdir -p "$d/var/lib/mysql"
    mountpoint -q "$d/var/lib/mysql" || mount --bind "$DATA/mysql" "$d/var/lib/mysql" 2>/dev/null \
      || log "WARNING: could not bind $DATA/mysql to $d/var/lib/mysql"
  fi
  if [ "$name" = solr ]; then
    mkdir -p "$d/var/solr"
    mountpoint -q "$d/var/solr" || mount --bind "$DATA/solr" "$d/var/solr" 2>/dev/null \
      || log "WARNING: could not bind $DATA/solr to $d/var/solr"
  fi
  if [ "$name" = app ]; then
    mkdir -p "$d/archivesspace/data"
    mountpoint -q "$d/archivesspace/data" || mount --bind "$DATA/aspace" "$d/archivesspace/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/aspace to $d/archivesspace/data"
  fi
  if [ "$name" = setup ]; then
    mkdir -p "$d/archivesspace/data"
    mountpoint -q "$d/archivesspace/data" || mount --bind "$DATA/aspace" "$d/archivesspace/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/aspace to $d/archivesspace/data"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3306 8081 8082 8085 8089 8091 8092 8983 5432 6379 "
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

write_env mysql "$TZV" \
  "MYSQL_ROOT_PASSWORD=${MYSQL_ROOT_PASSWORD}" \
  "MYSQL_DATABASE=archivesspace" \
  "MYSQL_USER=as" \
  "MYSQL_PASSWORD=${AS_DB_PASSWORD}"
printf '%s\n' 'docker-entrypoint.sh' 'mysqld' '--character-set-server=utf8mb4' '--log_bin_trust_function_creators=1' '--bind-address=127.0.0.1' '--mysqlx=OFF' '--innodb_buffer_pool_size=256M' > "$RUN/mysql.argv"

write_env solr "$TZV" \
  "SOLR_JETTY_HOST=127.0.0.1" \
  "SOLR_HEAP=512m"
printf '%s\n' 'docker-entrypoint.sh' 'solr-create' '-p' '8983' '-c' 'archivesspace' '-d' 'archivesspace' > "$RUN/solr.argv"

write_env app "$TZV" \
  "APPCONFIG_DB_URL=jdbc:mysql://127.0.0.1:3306/archivesspace?useUnicode=true&characterEncoding=UTF-8&user=as&password=${AS_DB_PASSWORD}&useSSL=false&allowPublicKeyRetrieval=true" \
  "ASPACE_DB_MIGRATE=true" \
  "APPCONFIG_SOLR_URL=http://127.0.0.1:8983/solr/archivesspace" \
  "APPCONFIG_FRONTEND_URL=http://127.0.0.1:8085" \
  "APPCONFIG_BACKEND_URL=http://127.0.0.1:8089" \
  "APPCONFIG_PUBLIC_URL=http://127.0.0.1:8081" \
  "APPCONFIG_OAI_URL=http://127.0.0.1:8082" \
  "APPCONFIG_INDEXER_URL=http://127.0.0.1:8091" \
  "APPCONFIG_DOCS_URL=http://127.0.0.1:8888" \
  "APPCONFIG_FRONTEND_PROXY_URL=${PUBLIC_URL}/staff/" \
  "APPCONFIG_PUBLIC_PROXY_URL=${PUBLIC_URL}/" \
  "APPCONFIG_OAI_PROXY_URL=${PUBLIC_URL}/oai" \
  "APPCONFIG_FRONTEND_COOKIE_SECRET=${COOKIE_SECRET}" \
  "APPCONFIG_PUBLIC_COOKIE_SECRET=${PUBLIC_COOKIE_SECRET}" \
  "APPCONFIG_PUBLIC_USER_SECRET=${PUBLIC_USER_SECRET}" \
  "APPCONFIG_SEARCH_USER_SECRET=${SEARCH_USER_SECRET}" \
  "APPCONFIG_STAFF_USER_SECRET=${STAFF_USER_SECRET}" \
  "APPCONFIG_FRONTEND_LOG_LEVEL=${APPCONFIG_FRONTEND_LOG_LEVEL:-info}" \
  "APPCONFIG_BACKEND_LOG_LEVEL=${APPCONFIG_BACKEND_LOG_LEVEL:-info}" \
  "APPCONFIG_PUI_LOG_LEVEL=${APPCONFIG_PUI_LOG_LEVEL:-info}" \
  "APPCONFIG_INDEXER_LOG_LEVEL=${APPCONFIG_INDEXER_LOG_LEVEL:-info}" \
  "JAVA_OPTS=-Djava.awt.headless=true -Dfile.encoding=UTF-8 -server -Xss512k"
pass_env app 'APPCONFIG_ENABLE_PUBLIC|APPCONFIG_OAI_REPOSITORY_NAME|APPCONFIG_EMAIL_DELIVERY_METHOD|APPCONFIG_EMAIL_SMTP_SETTINGS|APPCONFIG_DEFAULT_PAGE_SIZE|ASPACE_JAVA_XMX'

write_env setup "$TZV" \
  "NEW_ADMIN_PASSWORD=${ADMIN_PASSWORD}"
echo app > "$RUN/setup.rootfs"
printf '%s\n' '/bin/bash' '/usr/local/bin/icestore-admin-setup' > "$RUN/setup.argv"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "Staff app" "$PUBLIC_URL/staff/"
cred_add "User" "admin"
cred_add "Password" "$ADMIN_PASSWORD"

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi


log "starting mysql, solr, app, setup and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
