#!/bin/sh
# IceStore start script for VoucherVault. Runs as root.
#   - /opt/app/database (the ZimaOS data folder) goes to www-data (33).
#   - SECRET_KEY: made once, kept in database/.secret_key.
#   - DOMAIN: the host names VoucherVault answers to. Upstream's default,
#     localhost, refuses an IP address; any host is allowed unless set.
#   - Admin password: upstream prints a random one once in the log. On the
#     first start a helper waits for that admin, sets a made password
#     instead and keeps it in database/.admin_password, shown in the
#     CREDENTIALS box while that file exists.
#   - Redis for Celery (expiry notifications). It only passes jobs along
#     (the schedule is in the database), so it keeps nothing.
set -eu

DATA=/opt/app/database
PWFILE=$DATA/.admin_password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
mkdir -p "$DATA" /var/lib/redis

if [ ! -s "$DATA/.secret_key" ]; then
  (umask 077; python3 -c 'import secrets; print(secrets.token_urlsafe(48))' > "$DATA/.secret_key")
  echo "[icestore] first start: made the secret key"
fi
export SECRET_KEY="${SECRET_KEY:-$(cat "$DATA/.secret_key")}"
export DOMAIN="${DOMAIN:-*}"
export REDIS_URL="${REDIS_URL:-redis://127.0.0.1:6379/0}"

chown -R 33:33 "$DATA"
chown -R redis:redis /var/lib/redis

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  echo "[icestore] dry run: data folder and secret ready, stopping"
  exit 0
fi

case $REDIS_URL in
  redis://127.0.0.1:6379*)
    setpriv --reuid=redis --regid=redis --init-groups \
      redis-server --bind 127.0.0.1 --port 6379 --dir /var/lib/redis \
      --daemonize yes --logfile "" --save "" --appendonly no
    ;;
esac

as_app() { setpriv --reuid=33 --regid=33 --init-groups "$@"; }
creds() {
  cred_reset
  cred_add URL "http://<your ZimaOS IP>:7439"
  cred_add USER admin
  cred_add PASSWORD "$(cat "$PWFILE")"
  cred_note "Also saved in /DATA/AppData/vouchervault/database/.admin_password"
  cred_note "Change it under your profile, then delete that file."
}

if [ ! -f "$DATA/db.sqlite3" ] && [ ! -s "$PWFILE" ] && [ "${DB_ENGINE:-sqlite3}" = sqlite3 ]; then
  (umask 077; python3 -c 'import secrets; print(secrets.token_hex(12))' > "$PWFILE")
  chown 33:33 "$PWFILE"
  creds
  (
    cd /opt/app
    i=0
    while [ $i -lt 200 ]; do
      sleep 3; i=$((i + 1))
      if as_app python manage.py shell -c "
from django.contrib.auth.models import User
u = User.objects.filter(username='admin').first()
if not u: raise SystemExit(1)
u.set_password(open('$PWFILE').read().strip()); u.save()
" >/dev/null 2>&1; then
        log "admin password set; the one printed above no longer works"
        CRED_DELAY=1 /usr/local/lib/icestore/credentials.sh
        break
      fi
    done
  ) &
elif [ -s "$PWFILE" ]; then
  creds
  CRED_DELAY=40 /usr/local/lib/icestore/credentials.sh &
fi

# uWSGI and Celery write to the container's output as www-data.
chown 33 "/proc/$$/fd/1" "/proc/$$/fd/2"
exec setpriv --reuid=33 --regid=33 --init-groups "$@"
