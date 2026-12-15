#!/bin/bash
# IceStore start script for Elasticsearch.
#
#   - ELASTIC_PASSWORD set (from the app settings): used for the elastic
#     user. Blank or missing: the one in /icestore/elastic_password, or a new
#     random one on first start. Upstream's entrypoint puts it in the
#     keystore as the bootstrap password, which stays the elastic user's
#     password until you change it with the API.
#   - Every other blank variable is dropped, so the default is used.
#   - The data folder ZimaOS makes is root-owned; it is given to 1000:0.
set -euo pipefail

STATE=${ICESTORE_STATE:-/icestore}
DATA=${ES_DATA:-/usr/share/elasticsearch/data}
PASS_FILE=$STATE/elastic_password
PORT=7275
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$STATE" "$DATA"
chmod 700 "$STATE"
umask 077
made=0
if [ -n "${ELASTIC_PASSWORD:-}" ]; then
  printf '%s' "$ELASTIC_PASSWORD" > "$PASS_FILE.tmp"; mv "$PASS_FILE.tmp" "$PASS_FILE"
elif [ -s "$PASS_FILE" ]; then
  ELASTIC_PASSWORD=$(cat "$PASS_FILE")
else
  ELASTIC_PASSWORD=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')
  printf '%s' "$ELASTIC_PASSWORD" > "$PASS_FILE.tmp"; mv "$PASS_FILE.tmp" "$PASS_FILE"
  made=1
  log "first start: made a random password for the elastic user (elastic_password in the icestore folder)."
fi
umask 022
export ELASTIC_PASSWORD

# Upstream's entrypoint adds ELASTIC_PASSWORD to the keystore only when
# bootstrap.password is missing. Drop an old one (a container kept from
# before a password change), so the password shown below is always the one
# Elasticsearch uses.
KEYSTORE=/usr/share/elasticsearch/config/elasticsearch.keystore
if [ -f "$KEYSTORE" ] && chroot --userspec=1000:0 --skip-chdir / elasticsearch-keystore list 2>/dev/null | grep -qx bootstrap.password; then
  chroot --userspec=1000:0 --skip-chdir / elasticsearch-keystore remove bootstrap.password >/dev/null 2>&1 || \
    log "could not clear the old bootstrap password from the keystore."
fi

if [ "$(stat -c %u "$DATA")" != 1000 ]; then
  chown -R 1000:0 "$DATA"
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:$PORT"
cred_add USERNAME elastic
cred_add PASSWORD "$ELASTIC_PASSWORD"
if [ "$made" = 1 ]; then
  cred_note "Also saved in /DATA/AppData/elasticsearch/icestore/elastic_password."
else
  cred_note "If you changed the elastic password with the API, use your new one."
fi
# Elasticsearch answers nothing without a sign-in, so the URL carries it.
/usr/local/lib/icestore/credentials.sh "http://elastic:${ELASTIC_PASSWORD}@127.0.0.1:9200/" &

# Let the elasticsearch user write to Docker's stdout and stderr.
chown 1000 "/proc/$$/fd/1" "/proc/$$/fd/2"
# The image (Red Hat UBI minimal) has no setpriv; coreutils' chroot can
# change user without changing the root.
exec chroot --userspec=1000:0 --skip-chdir / env HOME=/usr/share/elasticsearch "$@"
