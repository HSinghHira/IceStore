#!/bin/bash
# First thing that runs in the container. Makes secrets, prepares the
# chroots and the database, writes each service's environment, then hands
# over to supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
META=${AIO_META:-/opt/meta}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
MANTICORE_CONF=${AIO_MANTICORE_CONF:-/opt/piler-aio/manticore.conf}
GATEWAY_PORT=8080

. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ---- PUBLIC_URL: piler builds its redirects from SITE_URL ----
PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7671}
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
# PILER_HOSTNAME: the archive's name (hostid, mail domain of its own emails).
PILER_HOSTNAME=${PILER_HOSTNAME:-$host}

# ---- folders under /data ----
#   /data/mariadb    metadata database
#   /data/manticore  full-text indexes
#   /data/etc        piler's /etc/piler (piler.conf, piler.key: back it up!)
#   /data/store      the archived emails (/var/piler/store)
STATE=$DATA/state
mkdir -p "$STATE/overrides" "$DATA/mariadb" "$DATA/manticore" "$DATA/etc" "$DATA/store"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret MYSQL_PASSWORD 16
ensure_secret ADMIN_PASSWORD 8
MYSQL_PASSWORD=$(secret MYSQL_PASSWORD)
ADMIN_PASSWORD_SET=${ADMIN_PASSWORD:-}
ADMIN_PASSWORD=${ADMIN_PASSWORD_SET:-$(secret ADMIN_PASSWORD)}

# ---- upstream's service names live on 127.0.0.1 ----
if ! grep -q ' manticore' "$HOSTS"; then
  echo "127.0.0.1 mysql manticore memcached" >> "$HOSTS"
fi

# ---- chroot services ----
bind_into() {
  local src=$1 dst=$2
  mkdir -p "$dst"
  mountpoint -q "$dst" || mount --bind "$src" "$dst" 2>/dev/null \
    || log "WARNING: could not bind $src to $dst"
}
chroot_extra() {
  local d=$1 name=$2 ids
  case $name in
    piler)
      # The image's /etc/piler goes into /data on the first start (a bind
      # mount, unlike upstream's named volume, starts empty).
      if [ -z "$(ls -A "$DATA/etc" 2>/dev/null)" ] && [ -d "$d/etc/piler" ]; then
        cp -a "$d/etc/piler/." "$DATA/etc/"
      fi
      bind_into "$DATA/etc" "$d/etc/piler"
      bind_into "$DATA/store" "$d/var/piler/store"
      ids=$(awk -F: '$1=="piler"{print $3":"$4}' "$d/etc/passwd")
      [ -n "$ids" ] && chown "$ids" "$DATA/store"
      ;;
    manticore)
      mkdir -p "$d/etc/manticoresearch"
      cp "$MANTICORE_CONF" "$d/etc/manticoresearch/manticore.conf"
      bind_into "$DATA/manticore" "$d/var/lib/manticore"
      ;;
  esac
  return 0
}
prep_chroots

# Piler's config-site.php is written once by start.sh; run-svc.sh keeps its
# SITE_URL in step with PUBLIC_URL on every start (a later line wins in PHP).
mkdir -p "$RUN"
printf '%s\n' "$PUBLIC_URL" > "$RUN/piler-url"

# ---- gateway ----
EXTRA_LISTEN=""
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" "$NGINX_TPL" > "$NGINX_OUT"

# ---- env files ----
mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

# Upstream's piler service environment. The admin password hash is set on
# every start, so the password in the CREDENTIALS box always works.
ADMIN_HASH=$(openssl passwd -1 "$ADMIN_PASSWORD")
write_env piler "$TZV" \
  "MANTICORE_HOSTNAME=127.0.0.1" \
  "MEMCACHED_HOSTNAME=127.0.0.1" \
  "MYSQL_HOSTNAME=127.0.0.1" \
  "MYSQL_DATABASE=piler" \
  "MYSQL_USER=piler" \
  "MYSQL_PASSWORD=$MYSQL_PASSWORD" \
  "PILER_HOSTNAME=$PILER_HOSTNAME" \
  "RT=1" \
  "ADMIN_USER_PASSWORD_HASH=$ADMIN_HASH"
write_env manticore "$TZV"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add USERNAME "admin@local"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_add SMTP "<your ZimaOS IP>, port 7672"
cred_note "The admin password is set on every start: change it with ADMIN_PASSWORD in the app settings, not in the web page. The built-in auditor@local account has upstream's default password auditor; change it under Administration, Users."
cred_note "Back up /DATA/AppData/piler/data, above all etc/piler.key: without it the archived emails can't be read."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

# ---- first-start database ----
chown -R mysql:mysql "$DATA/mariadb"
if [ ! -d "$DATA/mariadb/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mariadb" --auth-root-authentication-method=socket \
    --skip-test-db > /dev/null
  mkdir -p /run/mysqld
  chown mysql:mysql /run/mysqld
  setpriv --reuid=mysql --regid=mysql --init-groups /usr/sbin/mariadbd --datadir="$DATA/mariadb" \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  for _ in $(seq 60); do
    mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
    sleep 1
  done
  mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE IF NOT EXISTS piler CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'piler'@'127.0.0.1' IDENTIFIED BY '${MYSQL_PASSWORD}';
CREATE USER IF NOT EXISTS 'piler'@'localhost' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON piler.* TO 'piler'@'127.0.0.1';
GRANT ALL PRIVILEGES ON piler.* TO 'piler'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready"
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
