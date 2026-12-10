#!/bin/bash
# my_init.d step (before runit starts MariaDB, Redis and nginx), once per
# start:
#   - /shared/state/secrets.env: database, Redis, JWT and first admin
#     passwords, made on first start;
#   - first start: the MariaDB data folder;
#   - nginx: also listen on the PUBLIC_URL port, and while PUBLIC_URL still
#     says [ZIMAOS-IP-ADDRESS], show other addresses a page saying what to set.
set -euo pipefail

DATA=${AIO_DATA:-/shared}
STATE=$DATA/state
SECRETS=$STATE/secrets.env
NGINX_DIR=${SF_NGINX_DIR:-/etc/nginx}
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

mkdir -p "$STATE"
(umask 077; touch "$SECRETS")
chmod 600 "$SECRETS"

# JWT_PRIVATE_KEY signs Seahub's tokens (upstream asks for 32+ characters).
ensure_secret MYSQL_ROOT_PASSWORD 16
ensure_secret DB_PASSWORD 16
ensure_secret REDIS_PASSWORD 16
ensure_secret JWT_PRIVATE_KEY 24
ensure_secret ADMIN_PASSWORD 9 "Sf!"

PUBLIC_URL=${PUBLIC_URL:-}
[ -n "$PUBLIC_URL" ] || PUBLIC_URL='http://[ZIMAOS-IP-ADDRESS]:7154'
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*) PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
hostport=${PUBLIC_URL#*://}
hostport=${hostport%%/*}
host=${hostport%%:*}
port=""
[[ $hostport == *:* ]] && port=${hostport##*:}

if [[ $port =~ ^[0-9]+$ ]] && ! [[ $port =~ ^(80|3306|6379|8000|8080|8082|8083)$ ]]; then
  echo "listen $port;" > "$NGINX_DIR/icestore-listen.conf"
else
  : > "$NGINX_DIR/icestore-listen.conf"
fi
case $host in
  localhost|127.0.0.1)
    cat > "$NGINX_DIR/icestore-guard.conf" <<'NGX'
if ($host !~* "^(localhost|127\.0\.0\.1)$") {
    return 503 "Seafile is not set up for this address yet.\n\nPUBLIC_URL still has no ZimaOS IP in it, so uploads and downloads would go to localhost.\n\nOpen the Seafile app settings in ZimaOS, set PUBLIC_URL to http://$host:7154 and save. The app restarts and then works at that address.\n";
}
NGX
    ;;
  *) : > "$NGINX_DIR/icestore-guard.conf" ;;
esac

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run (prep) finished"
  exit 0
fi

mkdir -p "$DATA/mysql"
chown -R mysql:mysql "$DATA/mysql"
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database folder"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db \
    --auth-root-authentication-method=socket >/dev/null
fi
