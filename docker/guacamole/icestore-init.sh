#!/bin/bash
# IceStore start script for Guacamole. Runs as root, then hands over to
# upstream's /startup.sh (database setup, then supervisord).
#
#   - /config/icestore/secrets.env: the guacadmin password, made on first
#     start. GUACADMIN_PASSWORD set in the app settings wins.
#   - A background job waits for the database and sets that password, but
#     only while guacadmin still has upstream's default password (guacadmin).
#     A password you change in Guacamole is never touched.
#   - Every blank variable is dropped, so the default is used.
set -euo pipefail

DATA=${ICESTORE_DATA:-/config/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
ensure_secret ADMIN_PASSWORD 12
PASSWORD_SET=
if [ -n "${GUACADMIN_PASSWORD:-}" ]; then PASSWORD_SET=1; pass=$GUACADMIN_PASSWORD; else pass=$(secret ADMIN_PASSWORD); fi
[ -n "$pass" ] || { log "could not make the guacadmin password"; exit 1; }
case $pass in *"'"*) log "GUACADMIN_PASSWORD can't contain a single quote"; exit 1 ;; esac
unset GUACADMIN_PASSWORD

# Upstream's default guacadmin hash (password "guacadmin" with its fixed salt).
DEFAULT_HASH=CA458A7D494E3BE824F5E1E175A1556C0F8EEF2C2D7DF3633BEC4A29C4411960
salt=$(openssl rand -hex 32 | tr 'a-f' 'A-F')
SQL="UPDATE guacamole_user SET password_salt = decode('$salt', 'hex'),
  password_hash = sha256(convert_to('$pass' || '$salt', 'UTF8')), password_date = now()
  WHERE entity_id = (SELECT entity_id FROM guacamole_entity WHERE name = 'guacadmin' AND type = 'USER')
  AND password_hash = decode('$DEFAULT_HASH', 'hex');"

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: salt_len=${#salt} sql_ok=$([ -n "$SQL" ] && echo yes)"
  exit 0
fi

# Sets the password once the guacamole tables exist (first start: a minute
# or two), then exits. Runs in the background so upstream starts as usual.
set_password() {
  local i out
  for i in $(seq 200); do
    sleep 6
    out=$(gosu postgres psql -X -q -t -A -v ON_ERROR_STOP=1 -U "${POSTGRES_USER:-guacamole}" \
      -d "${POSTGRES_DB:-guacamole_db}" -c "$SQL" 2>/dev/null) || continue
    log "guacadmin password checked${out:+ ($out)}"
    return 0
  done
  log "gave up setting the guacadmin password; the database never answered"
}
set_password &

cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7189/")"
cred_add USERNAME guacadmin
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in GUACADMIN_PASSWORD)"
else
  cred_add PASSWORD "$pass"
  cred_note "Also saved in /DATA/AppData/guacamole/config/icestore/secrets.env"
fi
cred_note "Set only while guacadmin still has the default password; change it later in Guacamole."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8080/" &

exec /startup.sh "$@"
