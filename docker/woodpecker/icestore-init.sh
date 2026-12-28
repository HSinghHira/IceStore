#!/bin/sh
# IceStore start script for Woodpecker CI. Runs as root, once per start:
#   - WOODPECKER_AGENT_SECRET: the value from the app settings, else the one
#     saved in /var/lib/woodpecker/.icestore-secrets.env (made on first start).
#   - WOODPECKER_HOST still holding [ZIMAOS-IP-ADDRESS] becomes localhost, with
#     a warning, so the server starts; sign-in needs the real address.
#   - Without any forge set, it explains what to add and waits instead of
#     restarting in a loop.
#   - Every blank variable is dropped, so Woodpecker uses its default.
# Then the built-in agent (root, for the Docker socket) runs in the
# background, restarted if it stops, and the server runs as woodpecker.
set -eu

DATA=/var/lib/woodpecker
SECRETS=$DATA/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"
umask 022
if [ -z "${WOODPECKER_AGENT_SECRET:-}" ]; then
  if ! grep -q '^WOODPECKER_AGENT_SECRET=' "$SECRETS"; then
    echo "WOODPECKER_AGENT_SECRET=$(head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n')" >> "$SECRETS"
    log "first start: made the agent secret (saved in the data folder)"
  fi
  WOODPECKER_AGENT_SECRET=$(secret WOODPECKER_AGENT_SECRET)
fi
export WOODPECKER_AGENT_SECRET

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

WOODPECKER_HOST=${WOODPECKER_HOST:-http://[ZIMAOS-IP-ADDRESS]:8441}
case $WOODPECKER_HOST in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "WOODPECKER_HOST is still $WOODPECKER_HOST: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, or sign-in sends you to localhost"
    WOODPECKER_HOST=$(printf '%s' "$WOODPECKER_HOST" | sed 's/\[ZIMAOS-IP-ADDRESS\]/localhost/') ;;
esac
export WOODPECKER_HOST
chown -R woodpecker "$DATA" 2>/dev/null || true

forge=""
for f in GITEA FORGEJO GITHUB GITLAB BITBUCKET BITBUCKET_DC; do
  eval "val=\${WOODPECKER_$f:-}"
  [ "$val" = true ] && forge=$f
done
if [ -z "$forge" ]; then
  log "no forge is set. Add one in the app settings (for Gitea: WOODPECKER_GITEA=true, WOODPECKER_GITEA_URL, WOODPECKER_GITEA_CLIENT, WOODPECKER_GITEA_SECRET; see the Variables tab), then restart the app"
  exec sleep infinity
fi

cred_reset
cred_add URL "$(cred_url "$WOODPECKER_HOST")"
cred_add "AGENT SECRET" "$WOODPECKER_AGENT_SECRET"
cred_note "Sign in with your $(echo "$forge" | tr 'A-Z_' 'a-z ') account. The agent secret is only for extra agents on other machines."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8000/healthz &

# Built-in agent: talks to the server over gRPC on 127.0.0.1:9000.
(
  export WOODPECKER_SERVER=127.0.0.1:9000 WOODPECKER_BACKEND=${WOODPECKER_BACKEND:-docker} \
         WOODPECKER_AGENT_CONFIG_FILE=$DATA/agent.conf WOODPECKER_HOSTNAME=${WOODPECKER_HOSTNAME:-zimaos}
  sleep 5
  while :; do
    /bin/woodpecker-agent || true
    sleep 10
  done
) &

exec su-exec woodpecker /bin/woodpecker-server "$@"
