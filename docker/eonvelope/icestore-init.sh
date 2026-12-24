#!/bin/bash
# IceStore start script for Eonvelope. Runs as root, once per start, then
# hands over to upstream's s6 /init:
#
#   - /data/secrets.env: SECRET_KEY, the database password and the admin
#     password, made on the first start. An ADMIN_PASSWORD you set wins on
#     the first start (upstream only makes the admin user once).
#   - the database settings point at the MariaDB inside the container.
#   - ALLOWED_HOSTS defaults to * so the ZimaOS address works.
#   - the CREDENTIALS box in the log shows the sign-in.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"
ensure_secret SECRET_KEY 48
ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASSWORD_GEN 9
umask 022
[ -n "$(secret DB_PASSWORD)" ] || { log "could not make the database password"; exit 1; }
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD_GEN)

export SECRET_KEY="$(secret SECRET_KEY)"
export DATABASE_TYPE=mysql DATABASE_HOST=127.0.0.1 DATABASE_PORT=3306
export DATABASE=eonvelope DATABASE_USER=eonvelope DATABASE_PASSWORD="$(secret DB_PASSWORD)"
export DJANGO_SUPERUSER_PASSWORD="$ADMIN_PASSWORD"
[ -n "${ALLOWED_HOSTS:-}" ] || export ALLOWED_HOSTS='*'

# ---- your settings: blank means Eonvelope's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

cred_reset
cred_add URL "https://<your ZimaOS IP>:7961"
cred_add USER admin
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "Eonvelope makes its own certificate: accept the browser warning. The password is the one from the first start; change it in your profile."
# Eonvelope only serves https with its own certificate, so wait with curl -k.
( i=0
  until curl -ksf -o /dev/null -m 5 https://127.0.0.1:443/ || [ "$i" -ge 200 ]; do i=$((i + 1)); sleep 3; done
  CRED_DELAY=1 /usr/local/lib/icestore/credentials.sh ) &

exec /init "$@"
