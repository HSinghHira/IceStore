#!/bin/sh
# IceStore start script for Directus. Runs as root, once per start:
#
#   - KEY and SECRET: set in the app settings wins; otherwise the ones in
#     /directus/database/.icestore-secrets, made on first start.
#   - ADMIN_EMAIL / ADMIN_PASSWORD: Directus makes this admin on its first
#     bootstrap only. A blank password means the one made on first start.
#   - DB_CLIENT: SQLite in /directus/database unless set.
#   - PUBLIC_URL: while it still has [ZIMAOS-IP-ADDRESS], it is left out and
#     the log says so (Directus then uses relative links).
#   - Every blank variable is dropped, so Directus uses its default.
# Then upstream's entrypoint runs Directus as the node user.
set -eu

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  case $v in PATH|HOME) ;; *) unset "$v" ;; esac
done

D=/directus/database
mkdir -p "$D" /directus/uploads /directus/extensions
f=$D/.icestore-secrets
if [ ! -s "$f" ]; then
  (umask 077
   { echo "KEY=$(head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n')"
     echo "SECRET=$(head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n')"
     echo "ADMIN_PASSWORD=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')"
   } > "$f.tmp" && mv "$f.tmp" "$f")
  echo "[icestore] first start: made KEY, SECRET and the admin password ($f)"
fi
get() { sed -n "s/^$1=//p" "$f"; }
[ -n "${KEY:-}" ] || KEY=$(get KEY)
[ -n "${SECRET:-}" ] || SECRET=$(get SECRET)
PASSWORD_SET=
if [ -n "${ADMIN_PASSWORD:-}" ]; then PASSWORD_SET=1; else ADMIN_PASSWORD=$(get ADMIN_PASSWORD); fi
ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
export KEY SECRET ADMIN_EMAIL ADMIN_PASSWORD

if [ -z "${DB_CLIENT:-}" ]; then
  export DB_CLIENT=sqlite3 DB_FILENAME=$D/data.db
fi

case ${PUBLIC_URL:-} in
  *"[ZIMAOS-IP-ADDRESS]"*)
    echo "[icestore] PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7099, so links in emails and files work."
    unset PUBLIC_URL ;;
esac

chown -R node:node "$D" /directus/uploads /directus/extensions

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "$(cred_url "${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7099}/admin")"
cred_add EMAIL "$ADMIN_EMAIL"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$ADMIN_PASSWORD"
  cred_note "Also saved in /DATA/AppData/directus/database/.icestore-secrets"
fi
cred_note "Directus makes this admin on the first start only; change the password later in Directus."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8055/server/health &

# Docker hands stdout/stderr to root; let node write to them.
chown node "/proc/$$/fd/1" "/proc/$$/fd/2"
exec su-exec node docker-entrypoint.sh "$@"
