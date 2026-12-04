#!/bin/sh
# IceStore start script for Claude Code. Runs as root, once per start, then
# hands over to upstream's /init (s6-overlay), which chowns the config and
# workspace folders to the claude user and starts ttyd and the APIs.
#
#   - AUTH_PASSWORD set (from the app settings): that password is used and
#     written to password.txt.
#   - AUTH_PASSWORD blank: the password already in password.txt is used, or
#     a new random one is made on first start.
#   - Settings left empty in ZimaOS get the image's defaults back.
set -eu

CONF=/home/claude/.claude
PASS_FILE=$CONF/password.txt
log() { echo "[icestore] $*"; }

mkdir -p "$CONF" /home/claude/workspace

umask 077
PASSWORD_SET=${AUTH_PASSWORD:-}
if [ -n "$PASSWORD_SET" ]; then
  printf '%s' "$AUTH_PASSWORD" > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
elif [ ! -s "$PASS_FILE" ]; then
  head -c 18 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$PASS_FILE.tmp"
  [ -s "$PASS_FILE.tmp" ] || { log "could not make a password in $PASS_FILE"; exit 1; }
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  log "first start: made this install's login password in $PASS_FILE"
fi
AUTH_PASSWORD=$(cat "$PASS_FILE")
export AUTH_PASSWORD
umask 022

# ZimaOS passes a setting someone left empty as an empty string; these need
# a value, so put the image's defaults back (:= also replaces an empty one).
: "${CLAUDE_CONFIG_DIR:=$CONF}"
: "${PROXY_PORT:=8080}"
: "${MCP_PORT:=9090}"
: "${MCP_ENABLED:=false}"
: "${OPENAI_API_PORT:=9091}"
: "${OPENAI_API_ENABLED:=false}"
: "${CLAUDE_SESSION_TTL:=1800}"
export CLAUDE_CONFIG_DIR PROXY_PORT MCP_PORT MCP_ENABLED OPENAI_API_PORT \
       OPENAI_API_ENABLED CLAUDE_SESSION_TTL

# CREDENTIALS banner (docker/_common), printed in the background once the
# web terminal answers. lib.sh's log keeps the [icestore] tag.
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:6104"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in AUTH_PASSWORD)"
else
  cred_add PASSWORD "$AUTH_PASSWORD"
  cred_note "Also saved in /DATA/AppData/claudecode/config/password.txt"
fi
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:$PROXY_PORT/" &

exec /init "$@"
