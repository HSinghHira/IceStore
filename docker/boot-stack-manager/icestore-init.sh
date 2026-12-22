#!/bin/sh
# IceStore start script for Boot Stack Manager. Upstream refuses to start
# without MANAGER_PASSWORD (and with its CHANGE-THIS example value) or without
# a SESSION_SECRET of 32+ characters, and makes neither itself. This script
# fills them in, then runs upstream's command.
#
#   - MANAGER_USER blank or missing: admin.
#   - MANAGER_PASSWORD set: used as is. Blank or missing: the password in
#     /data/password.txt, made on first start and shown in the log.
#   - SESSION_SECRET set: used and written to /data/.session_secret. Blank or
#     missing: the secret in that file, made on first start.
#   - Every other setting left blank is dropped, so upstream's default is used.
set -eu

DATA=${CONFIG_DIR:-/data}
PASS_FILE=$DATA/password.txt
SECRET_FILE=$DATA/.session_secret
log() { echo "[icestore] $*"; }

# Write $2 to file $1 safely (temp file, then rename).
save() {
  printf '%s' "$2" > "$1.tmp"
  mv "$1.tmp" "$1"
}

# Random hex string, $1 bytes long (the image has no openssl).
random_hex() {
  head -c "$1" /dev/urandom | od -An -tx1 | tr -d ' \n'
}

umask 077
mkdir -p "$DATA" || { log "cannot create $DATA"; exit 1; }
touch "$DATA/.icestore-write-test" 2>/dev/null || { log "cannot write to $DATA; check the app's data folder"; exit 1; }
rm -f "$DATA/.icestore-write-test"

# ZimaOS passes a variable someone left empty as an empty string. Upstream
# would use "" as is (an empty docker path, no scan folders), so drop blanks.
[ -n "${MANAGER_USER:-}" ] || MANAGER_USER=admin
for v in DOCKER_BIN SCAN_DIRS UNIT_PREFIX UNIT_DIR ALLOW_HTTP COOKIE_SECURE; do
  eval "val=\${$v:-}"
  # shellcheck disable=SC2154
  [ -n "$val" ] || unset "$v"
done

# Session secret
if [ -n "${SESSION_SECRET:-}" ]; then
  if [ -s "$SECRET_FILE" ] && [ "$(cat "$SECRET_FILE")" != "$SESSION_SECRET" ]; then
    cp "$SECRET_FILE" "$SECRET_FILE.previous"
    log "SESSION_SECRET changed; everyone has to sign in again. The old one is in .session_secret.previous."
  fi
  save "$SECRET_FILE" "$SESSION_SECRET"
  [ "${#SESSION_SECRET}" -ge 32 ] || log "SESSION_SECRET must have at least 32 characters, or the app won't start."
elif [ -s "$SECRET_FILE" ]; then
  SESSION_SECRET=$(cat "$SECRET_FILE")
else
  SESSION_SECRET=$(random_hex 32)
  save "$SECRET_FILE" "$SESSION_SECRET"
  log "first start: made this install's session secret (.session_secret in the data folder)."
fi

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7333"
cred_add USERNAME "$MANAGER_USER"

# Login password
if [ -z "${MANAGER_PASSWORD:-}" ]; then
  if [ ! -s "$PASS_FILE" ]; then
    save "$PASS_FILE" "$(random_hex 12)"
    log "first start: made a random login password (password.txt in the data folder)."
  fi
  MANAGER_PASSWORD=$(cat "$PASS_FILE")
  cred_add PASSWORD "$MANAGER_PASSWORD"
  cred_note "Also saved in /DATA/AppData/boot-stack-manager/data/password.txt"
else
  cred_add PASSWORD "$MANAGER_PASSWORD"
fi
cred_note "Boot timers are written to the host as bootstack-<name>.service / .timer."

export MANAGER_USER MANAGER_PASSWORD SESSION_SECRET CONFIG_DIR="$DATA"

/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${PORT:-8080}/api/health" &

exec "$@"
