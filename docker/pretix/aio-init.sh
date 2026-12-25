#!/bin/bash
# pretix all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7808}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7808, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/redis" "$DATA/pretix" "$DATA/pretix-etc"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASS 12
DB_PASSWORD=$(secret DB_PASSWORD)
ADMIN_PASS=$(secret ADMIN_PASS)

ADMIN_EMAIL_V=${ADMIN_EMAIL:-admin@example.com}
mkdir -p "$DATA/pretix-etc"
cat > "$DATA/pretix-etc/pretix.cfg" <<CFG
[pretix]
instance_name=${PRETIX_INSTANCE_NAME:-pretix}
url=${PUBLIC_URL}
currency=${PRETIX_CURRENCY:-EUR}
datadir=/data
registration=${PRETIX_REGISTRATION:-off}
trust_x_forwarded_for=on
trust_x_forwarded_proto=on

[database]
backend=postgresql
name=pretix
user=pretix
password=${DB_PASSWORD}
host=127.0.0.1
port=5432

[mail]
from=${PRETIX_MAIL_FROM:-tickets@localhost}
host=${PRETIX_MAIL_HOST:-localhost}
port=${PRETIX_MAIL_PORT:-25}
user=${PRETIX_MAIL_USER:-}
password=${PRETIX_MAIL_PASSWORD:-}
tls=${PRETIX_MAIL_TLS:-off}
ssl=${PRETIX_MAIL_SSL:-off}

[redis]
location=redis://127.0.0.1:6379/0
sessions=true

[celery]
backend=redis://127.0.0.1:6379/1
broker=redis://127.0.0.1:6379/2
CFG
# pretix starts with the login admin@localhost / admin. This replaces it
# with the install's email and password, once, while it is unchanged.
cat > "$DATA/pretix-etc/admin_fix.py" <<'PY'
import os
from pretix.base.models import User
u = User.objects.filter(email="admin@localhost").first()
if u and u.check_password("admin"):
    u.email = os.environ["ADMIN_EMAIL_INIT"]
    u.set_password(os.environ["ADMIN_PASSWORD_INIT"])
    u.save()
    print("admin login set")
PY
chmod 644 "$DATA/pretix-etc/pretix.cfg" "$DATA/pretix-etc/admin_fix.py"

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = web ]; then
    mkdir -p "$d/data"
    mountpoint -q "$d/data" || mount --bind "$DATA/pretix" "$d/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/pretix to $d/data"
    own=$(awk -F: -v u='pretixuser' '$1==u||$3==u{print $3":"$4; exit}' "$d/etc/passwd" 2>/dev/null || true)
    [ -n "$own" ] && chown -R "$own" "$DATA/pretix" 2>/dev/null || true
    mkdir -p "$d/etc/pretix"
    mountpoint -q "$d/etc/pretix" || mount --bind "$DATA/pretix-etc" "$d/etc/pretix" 2>/dev/null \
      || log "WARNING: could not bind $DATA/pretix-etc to $d/etc/pretix"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 8000 5432 6379 5432 6379 "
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

write_env web "$TZV" \
  "HOME=/pretix" \
  "DJANGO_SETTINGS_MODULE=production_settings" \
  "DATA_DIR=/data/" \
  "NUM_WORKERS=${NUM_WORKERS:-2}" \
  "ADMIN_EMAIL_INIT=${ADMIN_EMAIL_V}" \
  "ADMIN_PASSWORD_INIT=${ADMIN_PASS}"
printf '%s\n' '/bin/bash' '-c' 'set -e; cd /pretix/src; mkdir -p /data/logs /data/media; python3 -m pretix migrate --noinput; python3 -m pretix shell < /etc/pretix/admin_fix.py; exec gunicorn pretix.wsgi --name pretix --workers $NUM_WORKERS --max-requests 1200 --max-requests-jitter 50 --log-level=info --bind=127.0.0.1:8000' > "$RUN/web.argv"

write_env worker "$TZV" \
  "HOME=/pretix" \
  "DJANGO_SETTINGS_MODULE=production_settings" \
  "DATA_DIR=/data/"
echo web > "$RUN/worker.rootfs"
printf '%s\n' '/bin/bash' '-c' 'cd /pretix/src && exec celery -A pretix.celery_app worker -l info' > "$RUN/worker.argv"

write_env cron "$TZV" \
  "HOME=/pretix" \
  "DJANGO_SETTINGS_MODULE=production_settings" \
  "DATA_DIR=/data/"
echo web > "$RUN/cron.rootfs"
printf '%s\n' '/bin/bash' '-c' 'cd /pretix/src; while true; do python3 -m pretix runperiodic; sleep 300; done' > "$RUN/cron.argv"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add "Admin page" "${PUBLIC_URL}/control/"
cred_add "Email" "$ADMIN_EMAIL_V"
cred_add "Password" "$ADMIN_PASS"
cred_note "The first start takes a few minutes while the database is set up."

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
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='pretix'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE pretix LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE pretix PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='pretix'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE pretix OWNER pretix;"
pg_stop_local

chown redis:redis "$DATA/redis"

log "starting PostgreSQL, Redis, web, worker, cron and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
