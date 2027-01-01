#!/bin/bash
# OpenSearch all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7838}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/os"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret OS_ADMIN 24
ensure_secret OS_KIBANA 24
ensure_secret OSD_COOKIE 40
OS_ADMIN=$(secret OS_ADMIN)
OS_KIBANA=$(secret OS_KIBANA)
OSD_COOKIE=$(secret OSD_COOKIE)

mkdir -p "$DATA/os"
[ "${AIO_DRY_RUN:-}" = 1 ] || chown -R 1000:1000 "$DATA/os"
OS_ADMIN_PASSWORD="Ice-$(secret OS_ADMIN)-Os"
OS_KIBANA_PASSWORD="Ice-$(secret OS_KIBANA)-Kb"
OSD_CONF=/opt/rootfs/dash/usr/share/opensearch-dashboards/config/opensearch_dashboards.yml
if [ -f "$OSD_CONF" ]; then
  sed -i '/^opensearch_security.cookie.password:/d' "$OSD_CONF"
  echo "opensearch_security.cookie.password: $(secret OSD_COOKIE)" >> "$OSD_CONF"
fi

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = os ]; then
    mkdir -p "$d/usr/share/opensearch/data"
    mountpoint -q "$d/usr/share/opensearch/data" || mount --bind "$DATA/os" "$d/usr/share/opensearch/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/os to $d/usr/share/opensearch/data"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 5601 9200 9300 9600 5432 6379 "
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

write_env os "$TZV" \
  "discovery.type=single-node" \
  "network.host=127.0.0.1" \
  "path.data=/usr/share/opensearch/data" \
  "OPENSEARCH_INITIAL_ADMIN_PASSWORD=${OS_ADMIN_PASSWORD}" \
  "OPENSEARCH_JAVA_OPTS=${OPENSEARCH_JAVA_OPTS:--Xms1g -Xmx1g}" \
  "DISABLE_PERFORMANCE_ANALYZER_AGENT_CLI=${DISABLE_PERFORMANCE_ANALYZER_AGENT_CLI:-true}"

write_env dash "$TZV" \
  "SERVER_HOST=127.0.0.1" \
  "OPENSEARCH_PASSWORD=${OS_KIBANA_PASSWORD}" \
  "I18N_LOCALE=${OPENSEARCH_DASHBOARDS_I18N_LOCALE:-en}"

write_env setup "$TZV" \
  "KIBANA_PASSWORD=${OS_KIBANA_PASSWORD}"
echo os > "$RUN/setup.rootfs"
printf '%s\n' '/bin/bash' '/usr/local/bin/icestore-os-setup' > "$RUN/setup.argv"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "User" "admin"
cred_add "Password" "$OS_ADMIN_PASSWORD"
cred_add "REST API" "port 7839 with the same user and password"

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi


log "starting os, dash, setup and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
