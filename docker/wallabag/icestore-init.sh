#!/bin/sh
# IceStore start script for wallabag. Upstream's /entrypoint.sh runs next:
# it writes parameters.yml, installs the SQLite database on the first start
# and starts nginx and php-fpm.
#
#   - SYMFONY__ENV__SECRET from the app settings, or made on the first start
#     and kept in /var/www/wallabag/data/icestore/secrets.env.
#   - The first user is wallabag; its password becomes WALLABAG_PASSWORD or
#     a made one, once, as soon as wallabag answers.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/var/www/wallabag/data/icestore}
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
ensure_secret SECRET 24
ensure_secret USER_PASSWORD 12
SYMFONY__ENV__SECRET=${SYMFONY__ENV__SECRET:-$(secret SECRET)}
PASSWORD_SET=
if [ -n "${WALLABAG_PASSWORD:-}" ]; then PASSWORD_SET=1; pass=$WALLABAG_PASSWORD; else pass=$(secret USER_PASSWORD); fi
unset WALLABAG_PASSWORD
[ -n "$SYMFONY__ENV__SECRET" ] && [ -n "$pass" ] || { log "could not make the secrets"; exit 1; }
export SYMFONY__ENV__SECRET
case ${SYMFONY__ENV__DOMAIN_NAME:-} in
  *ZIMAOS-IP-ADDRESS*)
    log "SYMFONY__ENV__DOMAIN_NAME still has [ZIMAOS-IP-ADDRESS]: set it to http://<your ZimaOS IP>:7223 in the app settings, or pages load without their styles" ;;
esac

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: secret_len=${#SYMFONY__ENV__SECRET} pass_len=${#pass} domain=${SYMFONY__ENV__DOMAIN_NAME:-<default>}"
  exit 0
fi

if [ ! -f "$DATA/password-set" ]; then
  (
    for _ in $(seq 1 180); do
      curl -fsS -o /dev/null http://127.0.0.1/api/info 2>/dev/null && break
      sleep 2
    done
    cd /var/www/wallabag
    if su -c "php bin/console fos:user:change-password wallabag '$pass' --env=prod" -s /bin/sh nobody; then
      touch "$DATA/password-set"
      log "set the password of the user wallabag"
    else
      log "could not set the password of the user wallabag; touch data/icestore/password-set to stop trying"
    fi
  ) &
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7223"
cred_add USER wallabag
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in WALLABAG_PASSWORD)"
else
  cred_add PASSWORD "$pass"
  cred_note "Also saved in /DATA/AppData/wallabag/data/icestore/secrets.env"
fi
cred_note "Change it later in Config, User information."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1/api/info" &

exec /entrypoint.sh "$@"
