#!/bin/bash
# IceStore start script for wger.
#
#   - Every blank variable is dropped, so wger's default is used.
#   - SECRET_KEY and the JWT keypair (JWT_PRIVATE_KEY / JWT_PUBLIC_KEY, used
#     by the mobile app and the API) are made on the first start and kept in
#     /data/icestore/secrets.env. A value set in the app settings wins.
#   - SITE_URL still holding [ZIMAOS-IP-ADDRESS] becomes
#     http://localhost:7273 so the app starts; exercise images need the real
#     address. It is also added to CSRF_TRUSTED_ORIGINS.
#   - The database is made with upstream's bootstrap, then the built-in
#     admin's password (adminadmin) is replaced (if either step fails the
#     script stops, so the known password is never served): WGER_ADMIN_PASSWORD if set,
#     else the saved or a new random one. A password changed in wger later
#     is kept.
#   - /data is given to the wger user (1000), then supervisord starts
#     upstream's entrypoint (as wger) and nginx.
set -euo pipefail

DATA=${ICESTORE_DATA:-/data}
STATE=$DATA/icestore
SECRETS=$STATE/secrets.env
PASS_FILE=$STATE/admin_password
PORT=7273
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
as_wger() { setpriv --reuid=1000 --regid=1000 --init-groups env HOME=/home/wger "$@"; }

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# wger's own time zone default is Europe/Berlin; follow ZimaOS instead.
[ -n "${TIME_ZONE:-}" ] || export TIME_ZONE=${TZ:-UTC}

url_note=""
case ${SITE_URL:-} in
  *ZIMAOS-IP-ADDRESS*|"")
    [ -z "${SITE_URL:-}" ] || {
      log "SITE_URL still has [ZIMAOS-IP-ADDRESS]: set it to http://<your ZimaOS IP>:$PORT in the app settings."
      url_note="SITE_URL is not set yet. Set it to http://<your ZimaOS IP>:$PORT in the app settings, or exercise images and links won't load on other devices."
    }
    SITE_URL="http://localhost:$PORT" ;;
esac
SITE_URL=${SITE_URL%/}
export SITE_URL
[ -n "${CSRF_TRUSTED_ORIGINS:-}" ] || export CSRF_TRUSTED_ORIGINS="$SITE_URL,http://localhost,http://127.0.0.1"

mkdir -p "$DATA/db" "$DATA/media" "$STATE"
chmod 700 "$STATE"
(umask 077; touch "$SECRETS")
chown -R 0:0 "$STATE"
if [ "$(stat -c %u "$DATA/db")" != 1000 ] || [ "$(stat -c %u "$DATA/media")" != 1000 ]; then
  chown -R 1000:1000 "$DATA/db" "$DATA/media"
fi

# ---- per-install secrets ----
if ! grep -q '^SECRET_KEY=' "$SECRETS"; then
  echo "SECRET_KEY=$(head -c 48 /dev/urandom | base64 | tr -d '\n/+=')" >> "$SECRETS"
  log "first start: made SECRET_KEY in icestore/secrets.env"
fi
if ! grep -q '^JWT_PRIVATE_KEY=' "$SECRETS"; then
  keys=$(as_wger python3 /home/wger/src/manage.py generate-jwt-keys 2>/dev/null | grep '^JWT_P' || true)
  if [ -n "$keys" ]; then
    printf '%s\n' "$keys" >> "$SECRETS"
    log "first start: made the JWT keypair in icestore/secrets.env"
  else
    log "could not make the JWT keypair; the mobile app's sign-in won't work until it is set."
  fi
fi
secret() { sed -n "s/^$1=//p" "$SECRETS" | head -n 1; }
export SECRET_KEY=${SECRET_KEY:-$(secret SECRET_KEY)}
k=$(secret JWT_PRIVATE_KEY); [ -n "${JWT_PRIVATE_KEY:-}" ] || [ -z "$k" ] || export JWT_PRIVATE_KEY="$k"
k=$(secret JWT_PUBLIC_KEY); [ -n "${JWT_PUBLIC_KEY:-}" ] || [ -z "$k" ] || export JWT_PUBLIC_KEY="$k"

# ---- database and admin password ----
cd /home/wger/src
if ! as_wger /home/wger/.local/bin/wger bootstrap --no-process-static; then
  # Never start with upstream's admin / adminadmin still in place: stop, and
  # Docker's restart policy tries again.
  log "wger bootstrap failed; stopping so the app doesn't start half set up."
  exit 1
fi

made=0
force=0
umask 077
if [ -n "${WGER_ADMIN_PASSWORD:-}" ]; then
  PASSWORD=$WGER_ADMIN_PASSWORD
  force=1
  printf '%s' "$PASSWORD" > "$PASS_FILE.tmp"; mv "$PASS_FILE.tmp" "$PASS_FILE"
elif [ -s "$PASS_FILE" ]; then
  PASSWORD=$(cat "$PASS_FILE")
else
  PASSWORD=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')
  printf '%s' "$PASSWORD" > "$PASS_FILE.tmp"; mv "$PASS_FILE.tmp" "$PASS_FILE"
  made=1
fi
umask 022
result=$(ICESTORE_ADMIN_PASSWORD=$PASSWORD ICESTORE_FORCE=$force \
  as_wger python3 manage.py shell -c "exec(open('/usr/local/lib/icestore/set-admin-password.py').read())" 2>/dev/null | tail -n 1 || true)
[ "$made" = 0 ] || [ "$result" != set ] || log "first start: gave the admin account a random password (icestore/admin_password)."

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "$SITE_URL")"
cred_add USERNAME admin
case $result in
  set)  cred_add PASSWORD "$PASSWORD"
        cred_note "Also saved in /DATA/AppData/wger/data/icestore/admin_password." ;;
  kept) cred_add PASSWORD "$PASSWORD"
        cred_note "If you changed the admin password in wger, use your new one." ;;
  *)    log "could not set the admin password ($result); stopping so admin / adminadmin is never left in place."
        exit 1 ;;
esac
[ -z "$url_note" ] || cred_note "$url_note"

# gunicorn and nginx write to Docker's stdout and stderr.
chown 1000 "/proc/$$/fd/1" "/proc/$$/fd/2"
exec "$@"
