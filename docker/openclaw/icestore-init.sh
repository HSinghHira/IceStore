#!/bin/bash
# IceStore start script for OpenClaw. Runs as root, once per start:
#
#   - OPENCLAW_GATEWAY_TOKEN: blank means the one in
#     /home/node/.openclaw/icestore-secrets.env, made on first start.
#   - first start (no openclaw.json yet): gateway.mode=local and
#     gateway.bind=lan, so the Control UI answers on the published port.
#   - /home/node/.config/openclaw (auth profile secrets) is kept in the
#     state folder too, so one bind folder holds everything.
#   - every blank variable is dropped, so OpenClaw uses its default.
#
# Then it runs the Gateway as node, the way upstream's compose file does.
set -euo pipefail

DATA=/home/node/.openclaw
SECRETS=$DATA/icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

as_node() { setpriv --reuid=node --regid=node --init-groups "$@"; }

mkdir -p "$DATA/workspace" "$DATA/auth-profile-secrets" /home/node/.config
if [ ! -L /home/node/.config/openclaw ]; then
  rm -rf /home/node/.config/openclaw
  ln -s "$DATA/auth-profile-secrets" /home/node/.config/openclaw
fi

umask 077
touch "$SECRETS"
ensure_secret OPENCLAW_GATEWAY_TOKEN 32
TOKEN_SET=
if [ -n "${OPENCLAW_GATEWAY_TOKEN:-}" ]; then
  TOKEN_SET=1
else
  OPENCLAW_GATEWAY_TOKEN=$(secret OPENCLAW_GATEWAY_TOKEN)
fi
export OPENCLAW_GATEWAY_TOKEN
umask 022

# ---- every blank variable: OpenClaw's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ZimaOS makes the bind folder as root; OpenClaw runs as node (uid 1000).
chown -R node:node /home/node/.config "$DATA"
chown root:root "$SECRETS"

# Docker hands stdout/stderr to root; let node reopen them.
chown node "/proc/$$/fd/1" "/proc/$$/fd/2"

cd /app
if [ ! -s "$DATA/openclaw.json" ]; then
  log "first start: setting gateway.mode=local and gateway.bind=lan"
  as_node node openclaw.mjs config set --batch-json \
    '[{"path":"gateway.mode","value":"local"},{"path":"gateway.bind","value":"lan"}]' >/dev/null
fi
# Keep the token in openclaw.json too, so `openclaw devices approve` and the
# other CLI commands run with docker exec find it without --token.
if ! grep -qF "\"$OPENCLAW_GATEWAY_TOKEN\"" "$DATA/openclaw.json"; then
  as_node node openclaw.mjs config set --batch-json \
    "[{\"path\":\"gateway.auth.mode\",\"value\":\"token\"},{\"path\":\"gateway.auth.token\",\"value\":\"$OPENCLAW_GATEWAY_TOKEN\"}]" >/dev/null
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7484"
cred_add TOKEN "$OPENCLAW_GATEWAY_TOKEN"
if [ -z "$TOKEN_SET" ]; then
  cred_note "Also saved in /DATA/AppData/openclaw/data/icestore-secrets.env"
fi
cred_note "Paste the token in the sign-in page. A new browser then shows a pairing code: approve it in a ZimaOS terminal with the command the page shows, like  docker exec -it -u node openclaw openclaw devices approve <id>"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:18789/ &

exec setpriv --reuid=node --regid=node --init-groups \
  node openclaw.mjs gateway --bind lan --port 18789 "$@"
