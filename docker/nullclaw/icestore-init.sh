#!/bin/sh
# IceStore start script for NullClaw. Runs once per start, as root.
#
#   NULLCLAW_GATEWAY_TOKEN comes from the app settings, else from
#   /nullclaw-data/.icestore-secrets.env (made on the first start); clients of
#   the web channel send it to /ws. The gateway needs NULLCLAW_API_KEY (or a
#   config.json made with nullclaw onboard in the data folder); until then the
#   script waits and says so in the log.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/nullclaw-data/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$(dirname "$SECRETS")"
umask 077
touch "$SECRETS"

# rnd BYTES: random hex. Read from /dev/urandom, so no openssl is needed.
rnd() { head -c "$1" /dev/urandom | od -An -tx1 | tr -d ' \n'; }

# keep NAME BYTES: the value set in the app settings wins; blank means the one
# saved in $SECRETS, made on the first start. Exports NAME.
keep() {
  eval "_v=\${$1:-}"
  if [ -z "$_v" ]; then
    if ! grep -q "^$1=" "$SECRETS"; then
      echo "$1=$(rnd "$2")" >> "$SECRETS"
      log "first start: made $1 (saved in the data folder)"
    fi
    _v=$(secret "$1")
  fi
  eval "$1=\$_v"
  export "$1"
}
umask 022
keep NULLCLAW_GATEWAY_TOKEN 24
[ -n "${NULLCLAW_ALLOW_PUBLIC_BIND:-}" ] || NULLCLAW_ALLOW_PUBLIC_BIND="true"
export NULLCLAW_ALLOW_PUBLIC_BIND
mkdir -p /nullclaw-data/workspace
while [ -z "${NULLCLAW_API_KEY:-}" ] && [ ! -s /nullclaw-data/config.json ]; do
  log "waiting: set NULLCLAW_API_KEY in the app settings (or run nullclaw onboard in the container's terminal)"
  sleep 60
done
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add URL "http://<your ZimaOS IP>:8473/health"
cred_note "Also saved in /DATA/AppData/nullclaw/data/.icestore-secrets.env (NULLCLAW_GATEWAY_TOKEN)"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/health &

exec "$@"
