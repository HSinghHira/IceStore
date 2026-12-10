#!/bin/sh
# IceStore start script for CookCLI. Runs as root, then becomes cookcli
# (uid 1000), the user upstream's image runs as.
#
#   - /recipes and /config are given to cookcli (ZimaOS makes them as root).
#   - First start: adds the user COOK_ADMIN_USER (default admin) with the
#     password from COOK_ADMIN_PASSWORD, or one made and kept in
#     /config/icestore/secrets.env. With a user, browsing stays open but
#     editing recipes, the pantry and the shopping list needs sign-in.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/config/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
ensure_secret ADMIN_PASSWORD 12
user=${COOK_ADMIN_USER:-admin}
PASSWORD_SET=
if [ -n "${COOK_ADMIN_PASSWORD:-}" ]; then PASSWORD_SET=1; pass=$COOK_ADMIN_PASSWORD; else pass=$(secret ADMIN_PASSWORD); fi
unset COOK_ADMIN_PASSWORD
[ -n "$pass" ] || { log "could not make the password"; exit 1; }

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: user=$user pass_len=${#pass}"
  exit 0
fi

mkdir -p /config/cook
for d in /recipes /config /config/cook; do
  mkdir -p "$d"
  [ "$(stat -c %u "$d")" = 1000 ] || chown 1000:1000 "$d"
done
find /config -mindepth 1 -maxdepth 1 ! -name icestore ! -user 1000 -exec chown -R 1000:1000 {} +

if [ ! -f "$DATA/user-added" ]; then
  if printf '%s\n' "$pass" | setpriv --reuid=1000 --regid=1000 --clear-groups env HOME=/config XDG_CONFIG_HOME=/config cook server user add "$user"; then
    touch "$DATA/user-added"
    log "added the user $user"
  else
    log "could not add the user $user (it may already exist); touch icestore/user-added to stop trying"
  fi
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7212"
cred_add USER "$user"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in COOK_ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$pass"
  cred_note "Also saved in /DATA/AppData/cookcli/config/icestore/secrets.env"
fi
cred_note "Anyone can read recipes; signing in is needed to change them."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:9080/" &

exec setpriv --reuid=1000 --regid=1000 --clear-groups env HOME=/config XDG_CONFIG_HOME=/config "$@"
