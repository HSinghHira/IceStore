#!/bin/sh
# IceStore start script for Kerberos Agent (the image's entrypoint; runs as root):
#
#   - AGENT_PASSWORD set in the app settings wins; blank means the one in
#     the config folder, made on first start (never the image's root/root)
#   - AGENT_USERNAME blank means zima
#   - fills an empty config folder with the image's defaults, hands the
#     folders to the agent user and runs the agent as that user
set -eu

SECRETS=/home/agent/data/config/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$(dirname "$SECRETS")"
umask 077
touch "$SECRETS"
# make_secret NAME BYTES: a random hex value, made once and kept in $SECRETS.
# (Plain /dev/urandom: not every image has openssl.)
make_secret() {
  if ! grep -q "^$1=" "$SECRETS"; then
    echo "$1=$(head -c "$2" /dev/urandom | od -An -tx1 | tr -d ' \n')" >> "$SECRETS"
    log "made $1"
  fi
}

for f in /home/agent/config.icestore/*; do
  [ -e "/home/agent/data/config/$(basename "$f")" ] || cp -a "$f" /home/agent/data/config/
done
make_secret PASSWORD 12
umask 022
[ -n "${AGENT_PASSWORD:-}" ] || AGENT_PASSWORD=$(secret PASSWORD)
export AGENT_PASSWORD
export AGENT_USERNAME="${AGENT_USERNAME:-zima}"
chown -R agent:kerberosio /home/agent/data/config /home/agent/data/recordings

cred_reset
cred_add URL "http://<your ZimaOS IP>:8230"
cred_add USERNAME "$AGENT_USERNAME"
cred_add PASSWORD "$AGENT_PASSWORD"
cred_note "Also saved in /DATA/AppData/kerberos-agent/config/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:80/health" &

cd /home/agent
exec setpriv --reuid=agent --regid=kerberosio --init-groups "$@"
