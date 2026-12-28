#!/bin/bash
# IceStore start script for TextGen.
#   - TEXTGEN_PASSWORD (the web UI sign-in) and TEXTGEN_API_KEY come from the
#     app settings, else from /data/secrets.env (made on the first start).
#   - /data is upstream's user_data folder (models, characters, presets,
#     chats, settings); it is filled from the image on the first start.
#   - The web UI listens on 7860 and the OpenAI-compatible API on 5000.
set -eu
DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$DATA"
if [ ! -d "$DATA/models" ]; then
  log "first start: copying upstream's user_data folder into /data"
  cp -an /app/user_data.dist/. "$DATA/"
fi
umask 077
touch "$SECRETS"
ensure_secret TEXTGEN_PASSWORD 18
ensure_secret TEXTGEN_API_KEY 32
umask 022
[ -n "${TEXTGEN_PASSWORD:-}" ] || TEXTGEN_PASSWORD=$(secret TEXTGEN_PASSWORD)
[ -n "${TEXTGEN_API_KEY:-}" ] || TEXTGEN_API_KEY=$(secret TEXTGEN_API_KEY)
: "${TEXTGEN_USER:=admin}"
printf '%s:%s\n' "$TEXTGEN_USER" "$TEXTGEN_PASSWORD" > /run/textgen-auth
chown -R textgen:textgen "$DATA" /run/textgen-auth
chmod 600 /run/textgen-auth

cred_reset
cred_add URL "http://<your ZimaOS IP>:8494"
cred_add USER "$TEXTGEN_USER"
cred_add PASSWORD "$TEXTGEN_PASSWORD"
cred_add API_KEY "$TEXTGEN_API_KEY"
cred_note "The API is on port 8495 (http://<your ZimaOS IP>:8495/v1). Both are also saved in /DATA/AppData/textgen/data/secrets.env."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:7860/" &

chown textgen "/proc/$$/fd/1" "/proc/$$/fd/2" || true
# shellcheck disable=SC2086
exec setpriv --reuid=textgen --regid=textgen --init-groups "$@" \
  --user-data-dir "$DATA" --listen --listen-host 0.0.0.0 --listen-port 7860 \
  --gradio-auth-path /run/textgen-auth --api --api-port 5000 --listen \
  --api-key "$TEXTGEN_API_KEY" ${TEXTGEN_EXTRA_FLAGS:-}
