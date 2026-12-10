#!/bin/bash
# IceStore start script for Aube. Runs as root, once per start:
#
#   - AUBE_USER / AUBE_PASSWORD: the sign-in nginx asks for. A blank password
#     means the one in /data/.icestore-password, made on first start.
#   - PUBLIC_URL becomes AUBE_PUBLIC_URL (links in notifications), unless it
#     still has [ZIMAOS-IP-ADDRESS]. Settings > Schedule > Public URL in Aube
#     wins over it.
#   - /data belongs to the node user Aube runs as (ZimaOS makes it as root).
#   - Every other blank variable is dropped, so Aube uses its default.
#
# Then supervisord runs Aube (8081) and nginx (8080).
set -euo pipefail

DATA=${ICESTORE_DATA:-/data}
PASS_FILE=$DATA/.icestore-password
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

mkdir -p "$DATA"

# ---- sign-in ----
[ -n "${AUBE_USER:-}" ] || AUBE_USER=admin
PASSWORD_SET=
if [ -n "${AUBE_PASSWORD:-}" ]; then
  PASSWORD_SET=1
elif [ -s "$PASS_FILE" ]; then
  AUBE_PASSWORD=$(cat "$PASS_FILE")
else
  (umask 077; openssl rand -hex 12 > "$PASS_FILE.tmp")
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  AUBE_PASSWORD=$(cat "$PASS_FILE")
  log "first start: made the sign-in password in /data/.icestore-password."
fi
chmod 600 "$PASS_FILE" 2>/dev/null || true

# ---- PUBLIC_URL ----
url=${PUBLIC_URL:-}
url=${url%/}
case $url in
  ""|*"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is not set yet: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP (or your https address) in the app settings, so notification links open Aube."
    url= ;;
esac
[ -z "$url" ] || [ -n "${AUBE_PUBLIC_URL:-}" ] || export AUBE_PUBLIC_URL=$url

# ---- every other blank variable: Aube's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
export AUBE_PORT=8081 AUBE_DATA_DIR="$DATA"

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: user=$AUBE_USER public=${AUBE_PUBLIC_URL:-unset}"
  exit 0
fi

mkdir -p /run/icestore
(umask 027; printf '%s:%s\n' "$AUBE_USER" "$(openssl passwd -apr1 "$AUBE_PASSWORD")" > /run/icestore/htpasswd)
chown root:www-data /run/icestore/htpasswd
chown -R node:node "$DATA"

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "${url:-http://[ZIMAOS-IP-ADDRESS]:7177}")"
cred_add USER "$AUBE_USER"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in AUBE_PASSWORD)"
else
  cred_add PASSWORD "$AUBE_PASSWORD"
  cred_note "Also saved in /DATA/AppData/aube/data/.icestore-password"
fi
cred_note "Then open Settings in Aube and connect your LLM (any OpenAI-compatible API)."
unset AUBE_PASSWORD

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
