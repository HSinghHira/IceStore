#!/bin/sh
# IceStore start script for ntfy (Alpine, root). It used to be an inline
# `entrypoint:` script in the compose file, which broke on ZimaOS: ZimaOS
# replaces `$` twice, so every `$$f` reached the shell empty ("can't create :
# nonexistent directory", "[icestore] cannot write").
#
#   - Settings left blank in ZimaOS are dropped, so the defaults below apply.
#   - The server is locked down unless you say otherwise: login on, login
#     required, default access deny-all, data in /var/lib/ntfy.
#   - NTFY_AUTH_USERS blank: an "admin" account whose password is in
#     /var/lib/ntfy/password.txt (made on the first start; write your own
#     there and restart to change it). Set: your own users, password.txt unused.
set -eu

DATA=/var/lib/ntfy
PASS_FILE=$DATA/password.txt
log() { echo "[icestore] $*"; }

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

: "${NTFY_CACHE_FILE:=$DATA/cache.db}"
: "${NTFY_AUTH_FILE:=$DATA/auth.db}"
: "${NTFY_AUTH_DEFAULT_ACCESS:=deny-all}"
: "${NTFY_ENABLE_LOGIN:=true}"
: "${NTFY_REQUIRE_LOGIN:=true}"
export NTFY_CACHE_FILE NTFY_AUTH_FILE NTFY_AUTH_DEFAULT_ACCESS NTFY_ENABLE_LOGIN NTFY_REQUIRE_LOGIN

mkdir -p "$DATA"
touch "$DATA/.icestore-write-test" 2>/dev/null || { log "cannot write to $DATA; check the app's data folder"; exit 1; }
rm -f "$DATA/.icestore-write-test"

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:6113"

if [ -z "${NTFY_AUTH_USERS:-}" ]; then
  if [ ! -s "$PASS_FILE" ]; then
    (
      umask 077
      head -c 18 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$PASS_FILE.tmp"
    )
    mv "$PASS_FILE.tmp" "$PASS_FILE"
    log "first start: made the admin password (password.txt in the app folder)."
  fi
  pw=$(tr -d '\r\n' < "$PASS_FILE")
  [ -n "$pw" ] || { log "password.txt is empty; delete it and restart to make a new one"; exit 1; }
  hash=$(printf '%s\n%s\n' "$pw" "$pw" | ntfy user hash 2>/dev/null) || hash=
  [ -n "$hash" ] || { log "could not hash the password in password.txt"; exit 1; }
  NTFY_AUTH_USERS="admin:$hash:admin"
  export NTFY_AUTH_USERS
  cred_add USERNAME admin
  cred_add PASSWORD "$pw"
  cred_note "Also in /DATA/AppData/ntfy/password.txt; change it there and restart."
else
  cred_note "You set the users with password hashes (NTFY_AUTH_USERS), so the passwords can't be shown here."
fi

/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:80/v1/health" &

exec ntfy "$@"
